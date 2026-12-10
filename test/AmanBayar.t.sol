// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import "../src/AmanBayar.sol";

/// Minimal ERC-20 mock with 6 decimals, like tUSD8.
contract MockUSD8 {
    string public name = "Test USD8";
    string public symbol = "tUSD8";
    uint8 public decimals = 6;
    uint256 public totalSupply;
    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;

    event Transfer(address indexed from, address indexed to, uint256 amount);
    event Approval(address indexed owner, address indexed spender, uint256 amount);

    function mint(address to, uint256 amount) external {
        balanceOf[to] += amount;
        totalSupply += amount;
        emit Transfer(address(0), to, amount);
    }

    function approve(address spender, uint256 amount) external returns (bool) {
        allowance[msg.sender][spender] = amount;
        emit Approval(msg.sender, spender, amount);
        return true;
    }

    function transfer(address to, uint256 amount) external returns (bool) {
        require(balanceOf[msg.sender] >= amount, "insufficient");
        balanceOf[msg.sender] -= amount;
        balanceOf[to] += amount;
        emit Transfer(msg.sender, to, amount);
        return true;
    }

    function transferFrom(address from, address to, uint256 amount) external returns (bool) {
        require(balanceOf[from] >= amount, "insufficient");
        require(allowance[from][msg.sender] >= amount, "allowance");
        allowance[from][msg.sender] -= amount;
        balanceOf[from] -= amount;
        balanceOf[to] += amount;
        emit Transfer(from, to, amount);
        return true;
    }
}

/// ERC-20 mock yang transfer/transferFrom-nya TIDAK mengembalikan bool
/// (gaya USDT lama). Kontrak AmanBayar harus tetap bekerja dengannya
/// lewat helper safe-transfer (low-level call).
contract MockNoReturnToken {
    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;

    event Transfer(address indexed from, address indexed to, uint256 amount);

    function mint(address to, uint256 amount) external {
        balanceOf[to] += amount;
        emit Transfer(address(0), to, amount);
    }

    function approve(address spender, uint256 amount) external returns (bool) {
        allowance[msg.sender][spender] = amount;
        return true;
    }

    function transfer(address to, uint256 amount) external {
        require(balanceOf[msg.sender] >= amount, "insufficient");
        balanceOf[msg.sender] -= amount;
        balanceOf[to] += amount;
        emit Transfer(msg.sender, to, amount);
    }

    function transferFrom(address from, address to, uint256 amount) external {
        require(balanceOf[from] >= amount, "insufficient");
        require(allowance[from][msg.sender] >= amount, "allowance");
        allowance[from][msg.sender] -= amount;
        balanceOf[from] -= amount;
        balanceOf[to] += amount;
        emit Transfer(from, to, amount);
    }
}

/// ERC-20 mock fee-on-transfer: 1% dari setiap transfer hangus (tetap di
/// kontrak token). AmanBayar harus MENOLAK token ini saat createEscrow
/// karena saldo kontrak akan kurang dari totalLocked.
contract MockFeeToken {
    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;

    event Transfer(address indexed from, address indexed to, uint256 amount);

    function mint(address to, uint256 amount) external {
        balanceOf[to] += amount;
        emit Transfer(address(0), to, amount);
    }

    function approve(address spender, uint256 amount) external returns (bool) {
        allowance[msg.sender][spender] = amount;
        return true;
    }

    function _takeFee(uint256 amount) internal pure returns (uint256) {
        return amount - (amount / 100); // 1% fee hangus
    }

    function transfer(address to, uint256 amount) external returns (bool) {
        require(balanceOf[msg.sender] >= amount, "insufficient");
        balanceOf[msg.sender] -= amount;
        balanceOf[to] += _takeFee(amount);
        emit Transfer(msg.sender, to, _takeFee(amount));
        return true;
    }

    function transferFrom(address from, address to, uint256 amount) external returns (bool) {
        require(balanceOf[from] >= amount, "insufficient");
        require(allowance[from][msg.sender] >= amount, "allowance");
        allowance[from][msg.sender] -= amount;
        balanceOf[from] -= amount;
        balanceOf[to] += _takeFee(amount);
        emit Transfer(from, to, _takeFee(amount));
        return true;
    }
}

contract AmanBayarTest is Test {
    AmanBayar public esc;
    MockUSD8 public token;

    address client = address(0xC11E);
    address freelancer = address(0xFEEE);
    address arbitrator = address(0xA881);

    uint256 constant M1 = 100_000000; // 100 tUSD8
    uint256 constant M2 = 50_000000; // 50 tUSD8

    function setUp() public {
        esc = new AmanBayar();
        token = new MockUSD8();
        token.mint(client, 1_000_000000);
        vm.prank(client);
        token.approve(address(esc), type(uint256).max);
    }

    function _amounts() internal pure returns (uint256[] memory a) {
        a = new uint256[](2);
        a[0] = M1;
        a[1] = M2;
    }

    function _deadlines() internal view returns (uint256[] memory d) {
        d = new uint256[](2);
        d[0] = block.timestamp + 1 days;
        d[1] = block.timestamp + 7 days;
    }

    function _create() internal returns (uint256 id) {
        return _createWithFee(0);
    }

    function _createWithFee(uint256 feeBps) internal returns (uint256 id) {
        vm.prank(client);
        id = esc.createEscrow(freelancer, arbitrator, address(token), _amounts(), _deadlines(), feeBps);
    }

    // Putaran 6: sengketa hanya bisa dibuka setelah arbiter menerima peran.
    function _acceptArb(uint256 id) internal {
        vm.prank(arbitrator);
        esc.acceptArbitration(id);
    }

    function testCreateLocksFunds() public {
        uint256 id = _create();
        assertEq(token.balanceOf(address(esc)), M1 + M2);
        assertEq(esc.escrowBalance(id), M1 + M2);
        assertEq(esc.milestoneCount(id), 2);
        (uint256 amt, uint256 dl, AmanBayar.MilestoneState st) = esc.getMilestone(id, 0);
        assertEq(amt, M1);
        assertEq(dl, block.timestamp + 1 days);
        assertEq(uint256(st), uint256(AmanBayar.MilestoneState.Locked));
    }

    function testReleasePaysFreelancer() public {
        uint256 id = _create();
        vm.prank(client);
        esc.releaseMilestone(id, 0);
        assertEq(token.balanceOf(freelancer), M1);
        assertEq(esc.escrowBalance(id), M2);
        (, , AmanBayar.MilestoneState st) = esc.getMilestone(id, 0);
        assertEq(uint256(st), uint256(AmanBayar.MilestoneState.Released));
    }

    function testOnlyClientCanRelease() public {
        uint256 id = _create();
        vm.prank(freelancer);
        vm.expectRevert("AmanBayar: only client");
        esc.releaseMilestone(id, 0);
    }

    function testDoubleReleaseReverts() public {
        uint256 id = _create();
        vm.prank(client);
        esc.releaseMilestone(id, 0);
        vm.prank(client);
        vm.expectRevert("AmanBayar: not locked");
        esc.releaseMilestone(id, 0);
    }

    function testClaimBeforeDeadlineReverts() public {
        uint256 id = _create();
        vm.prank(freelancer);
        vm.expectRevert("AmanBayar: deadline not passed");
        esc.claimExpired(id, 0);
    }

    function testClaimAfterDeadlinePaysFreelancer() public {
        uint256 id = _create();
        vm.warp(block.timestamp + 1 days + 1);
        vm.prank(freelancer);
        esc.claimExpired(id, 0);
        assertEq(token.balanceOf(freelancer), M1);
        assertEq(esc.escrowBalance(id), M2);
    }

    function testClaimByNonFreelancerReverts() public {
        uint256 id = _create();
        vm.warp(block.timestamp + 1 days + 1);
        vm.prank(client);
        vm.expectRevert("AmanBayar: only freelancer");
        esc.claimExpired(id, 0);
    }

    function testDisputeResolveToFreelancer() public {
        uint256 id = _create();
        _acceptArb(id);
        vm.prank(freelancer);
        esc.raiseDispute(id, 1);
        vm.prank(arbitrator);
        esc.resolveDispute(id, 1, true);
        assertEq(token.balanceOf(freelancer), M2);
    }

    function testDisputeResolveToClient() public {
        uint256 id = _create();
        uint256 before = token.balanceOf(client);
        _acceptArb(id);
        vm.prank(client);
        esc.raiseDispute(id, 1);
        vm.prank(arbitrator);
        esc.resolveDispute(id, 1, false);
        assertEq(token.balanceOf(client), before + M2);
        (, , AmanBayar.MilestoneState st) = esc.getMilestone(id, 1);
        assertEq(uint256(st), uint256(AmanBayar.MilestoneState.Refunded));
    }

    function testOnlyArbitratorResolves() public {
        uint256 id = _create();
        _acceptArb(id);
        vm.prank(client);
        esc.raiseDispute(id, 0);
        vm.prank(client);
        vm.expectRevert("AmanBayar: only arbitrator");
        esc.resolveDispute(id, 0, true);
    }

    function testArbitratorCannotTakeFunds() public {
        // Arbitrator can only pick a side; there is no path paying the arbitrator.
        uint256 id = _create();
        _acceptArb(id);
        vm.prank(client);
        esc.raiseDispute(id, 0);
        vm.prank(arbitrator);
        esc.resolveDispute(id, 0, true);
        assertEq(token.balanceOf(arbitrator), 0);
        assertEq(token.balanceOf(freelancer), M1);
    }

    function testReleaseDisputedReverts() public {
        uint256 id = _create();
        _acceptArb(id);
        vm.prank(client);
        esc.raiseDispute(id, 0);
        vm.prank(client);
        vm.expectRevert("AmanBayar: not locked");
        esc.releaseMilestone(id, 0);
    }

    function testCancelRefundsUntouchedEscrow() public {
        uint256 id = _create();
        uint256 before = token.balanceOf(client);
        vm.prank(client);
        esc.cancelEscrow(id);
        assertEq(token.balanceOf(client), before + M1 + M2);
        assertEq(esc.escrowBalance(id), 0);
    }

    function testCancelAfterReleaseRefundsOnlyLocked() public {
        // Putaran 3: cancel bukan lagi all-or-nothing. Milestone 0 sudah
        // dirilis (freelancer dibayar), cancel hanya mengembalikan
        // milestone 1 yang masih Locked.
        uint256 id = _create();
        vm.prank(client);
        esc.releaseMilestone(id, 0);
        uint256 before = token.balanceOf(client);
        vm.prank(client);
        esc.cancelEscrow(id);
        assertEq(token.balanceOf(client), before + M2);
        assertEq(token.balanceOf(freelancer), M1);
        assertEq(esc.escrowBalance(id), 0);
    }

    function testCancelWithDisputedMilestoneStaysActive() public {
        // Milestone 0 disengketakan, milestone 1 masih Locked: cancel
        // mengembalikan milestone 1, tapi escrow tetap aktif supaya
        // arbiter masih bisa menyelesaikan sengketa milestone 0.
        uint256 id = _create();
        _acceptArb(id);
        vm.prank(client);
        esc.raiseDispute(id, 0);
        uint256 before = token.balanceOf(client);
        vm.prank(client);
        esc.cancelEscrow(id);
        assertEq(token.balanceOf(client), before + M2);
        assertEq(esc.escrowBalance(id), M1);
        vm.prank(arbitrator);
        esc.resolveDispute(id, 0, true);
        assertEq(token.balanceOf(freelancer), M1);
    }

    function testCancelWithNothingLockedReverts() public {
        uint256 id = _create();
        vm.prank(client);
        esc.releaseMilestone(id, 0);
        vm.prank(client);
        esc.releaseMilestone(id, 1);
        vm.prank(client);
        vm.expectRevert("AmanBayar: nothing locked to refund");
        esc.cancelEscrow(id);
    }

    function testCreateValidations() public {
        uint256[] memory bad = new uint256[](1);
        bad[0] = 0;
        vm.prank(client);
        vm.expectRevert("AmanBayar: zero milestone");
        esc.createEscrow(freelancer, arbitrator, address(token), bad, _deadlinesShort(), 0);

        uint256[] memory past = new uint256[](1);
        past[0] = block.timestamp - 1;
        uint256[] memory one = new uint256[](1);
        one[0] = M1;
        vm.prank(client);
        vm.expectRevert("AmanBayar: deadline in past");
        esc.createEscrow(freelancer, arbitrator, address(token), one, past, 0);
    }

    function _deadlinesShort() internal view returns (uint256[] memory d) {
        d = new uint256[](1);
        d[0] = block.timestamp + 1 days;
    }

    function testFullHappyPathTwoMilestones() public {
        uint256 id = _create();
        vm.prank(client);
        esc.releaseMilestone(id, 0);
        vm.warp(block.timestamp + 7 days + 1);
        vm.prank(freelancer);
        esc.claimExpired(id, 1);
        assertEq(token.balanceOf(freelancer), M1 + M2);
        assertEq(esc.escrowBalance(id), 0);
        assertEq(token.balanceOf(address(esc)), 0);
    }

    // ---- Putaran 2 (5 Des 2026): netralitas arbiter + escrow yang dibatalkan ----

    function testCreateFreelancerIsClientReverts() public {
        vm.prank(client);
        vm.expectRevert("AmanBayar: freelancer is client");
        esc.createEscrow(client, arbitrator, address(token), _amounts(), _deadlines(), 0);
    }

    function testCreateArbitratorIsClientReverts() public {
        // Client-as-arbitrator could resolve every dispute in their own favour.
        vm.prank(client);
        vm.expectRevert("AmanBayar: arbitrator is client");
        esc.createEscrow(freelancer, client, address(token), _amounts(), _deadlines(), 0);
    }

    function testCreateArbitratorIsFreelancerReverts() public {
        vm.prank(client);
        vm.expectRevert("AmanBayar: arbitrator is freelancer");
        esc.createEscrow(freelancer, freelancer, address(token), _amounts(), _deadlines(), 0);
    }

    function _cancelledEscrow() internal returns (uint256 id) {
        id = _create();
        vm.prank(client);
        esc.cancelEscrow(id);
        assertEq(esc.escrowBalance(id), 0);
    }

    function testReleaseAfterCancelReverts() public {
        uint256 id = _cancelledEscrow();
        vm.prank(client);
        vm.expectRevert("AmanBayar: escrow cancelled");
        esc.releaseMilestone(id, 0);
    }

    function testClaimAfterCancelReverts() public {
        uint256 id = _cancelledEscrow();
        vm.warp(block.timestamp + 7 days + 1);
        vm.prank(freelancer);
        vm.expectRevert("AmanBayar: escrow cancelled");
        esc.claimExpired(id, 0);
    }

    function testDisputeAfterCancelReverts() public {
        uint256 id = _cancelledEscrow();
        vm.prank(client);
        vm.expectRevert("AmanBayar: escrow cancelled");
        esc.raiseDispute(id, 0);
    }

    // ---- Putaran 3 (6 Des 2026): anti-rug-pull, safe-transfer, cancel parsial,
    //      fee arbiter, sengketa pasca-deadline (temuan review Hermes) ----

    function testFreelancerAcceptOnlyFreelancer() public {
        uint256 id = _create();
        vm.prank(client);
        vm.expectRevert("AmanBayar: only freelancer");
        esc.freelancerAccept(id);
        vm.prank(freelancer);
        esc.freelancerAccept(id);
        (,,,,, bool cancelled, bool accepted, bool arbAccepted, , ) = esc.escrows(id);
        assertFalse(cancelled);
        assertTrue(accepted);
        assertFalse(arbAccepted); // freelancerAccept tidak menyentuh status arbiter
    }

    function testCancelBeforeAcceptAllowed() public {
        // Freelancer belum menerima: klien masih boleh batalkan sepihak.
        uint256 id = _create();
        uint256 before = token.balanceOf(client);
        vm.prank(client);
        esc.cancelEscrow(id);
        assertEq(token.balanceOf(client), before + M1 + M2);
    }

    function testCancelAfterAcceptWithoutApprovalReverts() public {
        // KRITIS (rug-pull): freelancer sudah menerima + kerja, klien tidak
        // boleh lagi menarik semua dana sepihak.
        uint256 id = _create();
        vm.prank(freelancer);
        esc.freelancerAccept(id);
        vm.prank(client);
        vm.expectRevert("AmanBayar: cancel needs freelancer approval");
        esc.cancelEscrow(id);
        assertEq(esc.escrowBalance(id), M1 + M2);
    }

    function testCancelAfterAcceptWithApprovalSucceeds() public {
        // Pembatalan bersama: freelancer menyetujui, klien membatalkan.
        uint256 id = _create();
        vm.prank(freelancer);
        esc.freelancerAccept(id);
        vm.prank(freelancer);
        esc.approveCancel(id);
        uint256 before = token.balanceOf(client);
        vm.prank(client);
        esc.cancelEscrow(id);
        assertEq(token.balanceOf(client), before + M1 + M2);
    }

    function testApproveCancelOnlyFreelancer() public {
        uint256 id = _create();
        vm.prank(freelancer);
        esc.freelancerAccept(id);
        vm.prank(client);
        vm.expectRevert("AmanBayar: only freelancer");
        esc.approveCancel(id);
    }

    function testDoubleAcceptReverts() public {
        uint256 id = _create();
        vm.prank(freelancer);
        esc.freelancerAccept(id);
        vm.prank(freelancer);
        vm.expectRevert("AmanBayar: already accepted");
        esc.freelancerAccept(id);
    }

    function testNoReturnTokenWorks() public {
        // Token gaya USDT lama (transfer tanpa return bool) tetap jalan
        // lewat helper safe-transfer.
        MockNoReturnToken noRet = new MockNoReturnToken();
        noRet.mint(client, 1_000_000000);
        vm.prank(client);
        noRet.approve(address(esc), type(uint256).max);
        vm.prank(client);
        uint256 id = esc.createEscrow(freelancer, arbitrator, address(noRet), _amounts(), _deadlines(), 0);
        assertEq(noRet.balanceOf(address(esc)), M1 + M2);
        vm.prank(client);
        esc.releaseMilestone(id, 0);
        assertEq(noRet.balanceOf(freelancer), M1);
    }

    function testFeeOnTransferTokenRejected() public {
        // Token yang memotong 1% saat funding: kontrak akan kekurangan dana
        // untuk payout terakhir — ditolak di createEscrow.
        MockFeeToken feeTok = new MockFeeToken();
        feeTok.mint(client, 1_000_000000);
        vm.prank(client);
        feeTok.approve(address(esc), type(uint256).max);
        vm.prank(client);
        vm.expectRevert("AmanBayar: fee-on-transfer token");
        esc.createEscrow(freelancer, arbitrator, address(feeTok), _amounts(), _deadlines(), 0);
    }

    function testArbitratorFeePaidOnResolve() public {
        // Fee 500 bps (5%) dari milestone 2 (50 tUSD8): arbiter dapat 2,5,
        // freelancer dapat 47,5 saat sengketa diputus untuk freelancer.
        uint256 id = _createWithFee(500);
        _acceptArb(id);
        vm.prank(client);
        esc.raiseDispute(id, 1);
        vm.prank(arbitrator);
        esc.resolveDispute(id, 1, true);
        assertEq(token.balanceOf(freelancer), 47_500000);
        assertEq(token.balanceOf(arbitrator), 2_500000);
    }

    function testArbitratorFeeOnRefund() public {
        uint256 id = _createWithFee(500);
        _acceptArb(id);
        vm.prank(client);
        esc.raiseDispute(id, 1);
        uint256 before = token.balanceOf(client);
        vm.prank(arbitrator);
        esc.resolveDispute(id, 1, false);
        assertEq(token.balanceOf(client), before + 47_500000);
        assertEq(token.balanceOf(arbitrator), 2_500000);
    }

    function testFeeTooHighReverts() public {
        vm.prank(client);
        vm.expectRevert("AmanBayar: fee too high");
        esc.createEscrow(freelancer, arbitrator, address(token), _amounts(), _deadlines(), 1001);
    }

    function testLateDisputeDoesNotBlockClaim() public {
        // Sengketa yang dibuka SETELAH deadline tidak boleh memblokir klaim
        // freelancer (klien tidak bisa front-run claimExpired).
        uint256 id = _create();
        vm.warp(block.timestamp + 1 days + 1);
        _acceptArb(id);
        vm.prank(client);
        esc.raiseDispute(id, 0);
        vm.prank(freelancer);
        esc.claimExpired(id, 0);
        assertEq(token.balanceOf(freelancer), M1);
    }

    function testDisputeBeforeDeadlineStillBlocksClaim() public {
        // Sengketa yang dibuka SEBELUM deadline tetap memblokir klaim —
        // sengketa itu harus diputus arbiter.
        uint256 id = _create();
        _acceptArb(id);
        vm.prank(client);
        esc.raiseDispute(id, 0);
        vm.warp(block.timestamp + 1 days + 1);
        vm.prank(freelancer);
        vm.expectRevert("AmanBayar: not locked");
        esc.claimExpired(id, 0);
        vm.prank(arbitrator);
        esc.resolveDispute(id, 0, true);
        assertEq(token.balanceOf(freelancer), M1);
    }

    // ---- Putaran 4 (6 Des 2026): Kwitansi Kerja (lompatan bedah juara) ----

    function _history(address who)
        internal
        view
        returns (uint256 completed, uint256 totalPaid, uint256 onTimeCount, uint256 disputeCount)
    {
        return esc.workHistory(who);
    }

    function testReceiptOnRelease() public {
        uint256 id = _create();
        vm.expectEmit(true, true, true, true, address(esc));
        emit AmanBayar.WorkReceipt(id, 0, freelancer, client, M1, true, false);
        vm.prank(client);
        esc.releaseMilestone(id, 0);
        (uint256 c, uint256 paid, uint256 onTime, uint256 disp) = _history(freelancer);
        assertEq(c, 1);
        assertEq(paid, M1);
        assertEq(onTime, 1);
        assertEq(disp, 0);
    }

    function testReceiptOnClaimLate() public {
        // Klaim pasca-deadline: dana cair setelah deadline -> onTime false.
        // Keterlambatan ini milik klien yang hilang, bukan freelancer.
        uint256 id = _create();
        vm.warp(block.timestamp + 1 days + 1);
        vm.expectEmit(true, true, true, true, address(esc));
        emit AmanBayar.WorkReceipt(id, 0, freelancer, client, M1, false, false);
        vm.prank(freelancer);
        esc.claimExpired(id, 0);
        (uint256 c, uint256 paid, uint256 onTime, uint256 disp) = _history(freelancer);
        assertEq(c, 1);
        assertEq(paid, M1);
        assertEq(onTime, 0);
        assertEq(disp, 0);
    }

    function testReceiptDisputedResolvedToFreelancer() public {
        // Sengketa sebelum deadline, diputus untuk freelancer sebelum deadline:
        // kwitansi tercatat disputed, tapi tetap on-time.
        uint256 id = _create();
        _acceptArb(id);
        vm.prank(client);
        esc.raiseDispute(id, 1);
        vm.expectEmit(true, true, true, true, address(esc));
        emit AmanBayar.WorkReceipt(id, 1, freelancer, client, M2, true, true);
        vm.prank(arbitrator);
        esc.resolveDispute(id, 1, true);
        (uint256 c, uint256 paid, uint256 onTime, uint256 disp) = _history(freelancer);
        assertEq(c, 1);
        assertEq(paid, M2);
        assertEq(onTime, 1);
        assertEq(disp, 1);
    }

    function testNoReceiptOnRefund() public {
        // Sengketa diputus untuk klien (refund): freelancer tidak dibayar,
        // jadi tidak ada kwitansi sama sekali.
        uint256 id = _create();
        _acceptArb(id);
        vm.prank(client);
        esc.raiseDispute(id, 1);
        vm.prank(arbitrator);
        esc.resolveDispute(id, 1, false);
        (uint256 c, uint256 paid, uint256 onTime, uint256 disp) = _history(freelancer);
        assertEq(c, 0);
        assertEq(paid, 0);
        assertEq(onTime, 0);
        assertEq(disp, 0);
    }

    function testReceiptAccumulatesAcrossEscrows() public {
        // Reputasi menumpuk antar escrow: klien berikutnya membaca totalnya.
        uint256 id1 = _create();
        vm.prank(client);
        esc.releaseMilestone(id1, 0);
        uint256 id2 = _create();
        vm.prank(client);
        esc.releaseMilestone(id2, 0);
        (uint256 c, uint256 paid, uint256 onTime, uint256 disp) = _history(freelancer);
        assertEq(c, 2);
        assertEq(paid, 2 * M1);
        assertEq(onTime, 2);
        assertEq(disp, 0);
    }

    function testWorkHistoryZeroForUnknown() public {
        (uint256 c, uint256 paid, uint256 onTime, uint256 disp) = _history(arbitrator);
        assertEq(c, 0);
        assertEq(paid, 0);
        assertEq(onTime, 0);
        assertEq(disp, 0);
    }

    // ---- Putaran 5 (8 Des 2026): ambang kwitansi anti-pumping (temuan Hermes R4 3.1) ----

    function _oneAmount(uint256 amt) internal pure returns (uint256[] memory a) {
        a = new uint256[](1);
        a[0] = amt;
    }

    function _oneDeadline() internal view returns (uint256[] memory d) {
        d = new uint256[](1);
        d[0] = block.timestamp + 1 days;
    }

    function _createOne(uint256 amt) internal returns (uint256 id) {
        return _createOneWithFee(amt, 0);
    }

    function _createOneWithFee(uint256 amt, uint256 feeBps) internal returns (uint256 id) {
        vm.prank(client);
        id = esc.createEscrow(freelancer, arbitrator, address(token), _oneAmount(amt), _oneDeadline(), feeBps);
    }

    function testDustReceiptNotRecorded() public {
        // Milestone debu 1 tUSD8 (< ambang 10): dana tetap dibayar, tapi
        // TIDAK ada kwitansi — completed tetap 0.
        uint256 id = _createOne(1_000000);
        vm.prank(client);
        esc.releaseMilestone(id, 0);
        assertEq(token.balanceOf(freelancer), 1_000000);
        (uint256 c, uint256 paid, uint256 onTime, uint256 disp) = _history(freelancer);
        assertEq(c, 0);
        assertEq(paid, 0);
        assertEq(onTime, 0);
        assertEq(disp, 0);
    }

    function testReceiptAtThresholdRecorded() public {
        // Tepat di ambang 10 tUSD8: kwitansi tercatat.
        uint256 id = _createOne(10_000000);
        vm.prank(client);
        esc.releaseMilestone(id, 0);
        (uint256 c, uint256 paid, uint256 onTime, uint256 disp) = _history(freelancer);
        assertEq(c, 1);
        assertEq(paid, 10_000000);
        assertEq(onTime, 1);
        assertEq(disp, 0);
    }

    function testMixedDustAndBigReceipt() public {
        // Escrow campuran debu 1 + besar 100: hanya yang besar tercatat.
        uint256[] memory amounts = new uint256[](2);
        amounts[0] = 1_000000;
        amounts[1] = M1;
        vm.prank(client);
        uint256 id = esc.createEscrow(freelancer, arbitrator, address(token), amounts, _deadlines(), 0);
        vm.prank(client);
        esc.releaseMilestone(id, 0);
        vm.prank(client);
        esc.releaseMilestone(id, 1);
        assertEq(token.balanceOf(freelancer), 1_000000 + M1);
        (uint256 c, uint256 paid, uint256 onTime, uint256 disp) = _history(freelancer);
        assertEq(c, 1);
        assertEq(paid, M1);
        assertEq(onTime, 1);
        assertEq(disp, 0);
        assertEq(esc.avgReceiptValue(freelancer), M1);
    }

    function testAvgReceiptValue() public {
        assertEq(esc.avgReceiptValue(arbitrator), 0);
        uint256 id = _create();
        vm.prank(client);
        esc.releaseMilestone(id, 0); // 100 tUSD8
        vm.prank(client);
        esc.releaseMilestone(id, 1); // 50 tUSD8
        assertEq(esc.avgReceiptValue(freelancer), 75_000000);
    }

    function testPumpingAttackBlockedAtCreation() public {
        // Putaran 6: serangan pumping putaran 5 (20 milestone debu 1 unit)
        // kini DITOLAK di createEscrow — milestone di bawah 1 tUSD8 tidak
        // bisa dibuat sama sekali (MIN_MILESTONE_AMOUNT). Tes putaran 5
        // diganti: bukan lagi "debu dirilis tapi completed tetap 0", melainkan
        // "debu tidak bisa masuk kontrak". Pompa kwitansi tetap butuh
        // >= 10 tUSD8 per kwitansi (ambang putaran 5, tidak berubah).
        uint256[] memory amounts = new uint256[](20);
        uint256[] memory deadlines = new uint256[](20);
        for (uint256 i = 0; i < 20; i++) {
            amounts[i] = 1;
            deadlines[i] = block.timestamp + 1 days;
        }
        vm.prank(client);
        vm.expectRevert("AmanBayar: milestone below minimum");
        esc.createEscrow(freelancer, arbitrator, address(token), amounts, deadlines, 0);
        assertEq(token.balanceOf(address(esc)), 0);
    }

    // ---- Putaran 5 (8 Des 2026): dispute timeout (temuan Hermes R4 3.2) ----

    function testDisputeTimeoutBeforeTimeoutReverts() public {
        // Sengketa dibuka sebelum deadline; deadline lewat tapi 14 hari
        // sejak sengketa belum lewat — klaim timeout ditolak.
        uint256 id = _create();
        _acceptArb(id);
        vm.prank(client);
        esc.raiseDispute(id, 0);
        vm.warp(block.timestamp + 1 days + 1); // deadline milestone 0 lewat
        vm.prank(freelancer);
        vm.expectRevert("AmanBayar: dispute timeout not reached");
        esc.claimDisputeTimeout(id, 0);
        assertEq(esc.escrowBalance(id), M1 + M2);
    }

    function testDisputeTimeoutBeforeDeadlineReverts() public {
        // Sengketa dibuka 30 hari sebelum deadline; 14 hari sejak sengketa
        // lewat tapi deadline belum lewat — klaim timeout ditolak (butuh
        // KEDUA syarat: deadline lewat DAN 14 hari sejak sengketa).
        uint256[] memory amounts = new uint256[](1);
        amounts[0] = M1;
        uint256[] memory deadlines = new uint256[](1);
        deadlines[0] = block.timestamp + 30 days;
        vm.prank(client);
        uint256 id = esc.createEscrow(freelancer, arbitrator, address(token), amounts, deadlines, 0);
        _acceptArb(id);
        vm.prank(client);
        esc.raiseDispute(id, 0);
        vm.warp(block.timestamp + 14 days + 1);
        vm.prank(freelancer);
        vm.expectRevert("AmanBayar: deadline not passed");
        esc.claimDisputeTimeout(id, 0);
    }

    function testDisputeTimeoutPaysFreelancer() public {
        // Arbiter menghilang: sengketa dibuka, 14 hari + deadline lewat —
        // freelancer klaim penuh, tanpa fee (arbiter tidak bekerja), kwitansi
        // tercatat disputed + tidak tepat waktu (dana cair setelah deadline).
        uint256 id = _create();
        _acceptArb(id);
        vm.prank(client);
        esc.raiseDispute(id, 0);
        vm.warp(block.timestamp + 14 days + 1);
        vm.expectEmit(true, true, true, true, address(esc));
        emit AmanBayar.DisputeTimedOut(id, 0, freelancer, M1);
        vm.prank(freelancer);
        esc.claimDisputeTimeout(id, 0);
        assertEq(token.balanceOf(freelancer), M1);
        assertEq(token.balanceOf(arbitrator), 0);
        assertEq(esc.escrowBalance(id), M2);
        (uint256 c, uint256 paid, uint256 onTime, uint256 disp) = _history(freelancer);
        assertEq(c, 1);
        assertEq(paid, M1);
        assertEq(onTime, 0);
        assertEq(disp, 1);
        // Setelah klaim timeout, arbiter tidak bisa lagi membalikkan putusan.
        vm.prank(arbitrator);
        vm.expectRevert("AmanBayar: not disputed");
        esc.resolveDispute(id, 0, false);
    }

    function testDisputeTimeoutOnlyFreelancer() public {
        uint256 id = _create();
        _acceptArb(id);
        vm.prank(client);
        esc.raiseDispute(id, 0);
        vm.warp(block.timestamp + 14 days + 1);
        vm.prank(client);
        vm.expectRevert("AmanBayar: only freelancer");
        esc.claimDisputeTimeout(id, 0);
    }

    function testDisputeTimeoutNotDisputedReverts() public {
        uint256 id = _create();
        vm.warp(block.timestamp + 14 days + 1);
        vm.prank(freelancer);
        vm.expectRevert("AmanBayar: not disputed");
        esc.claimDisputeTimeout(id, 0);
    }

    // ---- Putaran 5 (8 Des 2026): fee arbiter dibulatkan ke atas (temuan Hermes R4 3.3) ----

    function testArbitratorFeeRoundsUpAtMinimum() public {
        // Putaran 6: milestone terkecil yang bisa dibuat adalah 1 tUSD8 +
        // 1 unit (1_000001), jadi tes pembulatan putaran 5 (500 unit) diganti
        // ke ambang minimum: 1_000001 unit @ 10 bps — hitungan lama
        // (1_000001*10)/10000 = 1000, hitungan baru (pembulatan ke atas)
        // = 1001, freelancer 999_000. Fee tetap dibulatkan ke atas walau
        // milestone-nya bukan lagi debu 500 unit.
        uint256 id = _createOneWithFee(1_000001, 10);
        vm.prank(arbitrator);
        esc.acceptArbitration(id);
        vm.prank(client);
        esc.raiseDispute(id, 0);
        vm.prank(arbitrator);
        esc.resolveDispute(id, 0, true);
        assertEq(token.balanceOf(arbitrator), 1001);
        assertEq(token.balanceOf(freelancer), 999_000);
    }

    function testArbitratorFeeRoundsUpOnRefundAtMinimum() public {
        // Sama, tapi putusan untuk klien: klien dapat 999_000, arbiter 1001.
        uint256 id = _createOneWithFee(1_000001, 10);
        vm.prank(arbitrator);
        esc.acceptArbitration(id);
        vm.prank(client);
        esc.raiseDispute(id, 0);
        uint256 before = token.balanceOf(client);
        vm.prank(arbitrator);
        esc.resolveDispute(id, 0, false);
        assertEq(token.balanceOf(arbitrator), 1001);
        assertEq(token.balanceOf(client), before + 999_000);
    }

    function testArbitratorFeeExactUnchanged() public {
        // Fee yang sudah bulat tidak berubah oleh pembulatan ke atas:
        // 50 tUSD8 @ 500 bps = 2,5 tUSD8 persis (tes putaran 3 tetap hijau).
        uint256 id = _createWithFee(500);
        _acceptArb(id);
        vm.prank(client);
        esc.raiseDispute(id, 1);
        vm.prank(arbitrator);
        esc.resolveDispute(id, 1, true);
        assertEq(token.balanceOf(arbitrator), 2_500000);
        assertEq(token.balanceOf(freelancer), 47_500000);
    }

    function testArbitratorFeeZeroWhenBpsZero() public {
        // feeBps 0 tetap 0 — pembulatan ke atas tidak menciptakan fee.
        // Putaran 6: jumlah diubah 500 → 1_000001 (milestone minimum yang
        // bisa dibuat); freelancer menerima penuh 1_000001.
        uint256 id = _createOne(1_000001);
        vm.prank(arbitrator);
        esc.acceptArbitration(id);
        vm.prank(client);
        esc.raiseDispute(id, 0);
        vm.prank(arbitrator);
        esc.resolveDispute(id, 0, true);
        assertEq(token.balanceOf(arbitrator), 0);
        assertEq(token.balanceOf(freelancer), 1_000001);
    }

    // ---- Putaran 6 (8 Des 2026): minimum milestone 1 tUSD8
    //      (rekomendasi Hermes R5 #2) ----

    function testMilestoneBelowMinimumReverts() public {
        // Milestone 0,5 tUSD8 (500_000 unit) ditolak dengan pesan jelas —
        // di bawah MIN_MILESTONE_AMOUNT (1 tUSD8).
        vm.prank(client);
        vm.expectRevert("AmanBayar: milestone below minimum");
        esc.createEscrow(freelancer, arbitrator, address(token), _oneAmount(500_000), _oneDeadline(), 0);
        assertEq(token.balanceOf(address(esc)), 0);
    }

    function testMilestoneAtMinimumAccepted() public {
        // Tepat 1 tUSD8: diterima, dana terkunci, rilis membayar penuh.
        // Di bawah ambang kwitansi 10 tUSD8, jadi tidak ada kwitansi —
        // milestone kecil yang sah tetap bisa dibuat, hanya reputasinya
        // yang tidak tercatat (aturan putaran 5, tidak berubah).
        uint256 id = _createOne(1_000000);
        assertEq(esc.escrowBalance(id), 1_000000);
        vm.prank(client);
        esc.releaseMilestone(id, 0);
        assertEq(token.balanceOf(freelancer), 1_000000);
        (uint256 c, uint256 paid, , ) = _history(freelancer);
        assertEq(c, 0);
        assertEq(paid, 0);
    }

    function testMilestoneAboveMinimumAccepted() public {
        // 10 tUSD8 tetap diterima (dan menulis kwitansi, seperti putaran 5).
        uint256 id = _createOne(10_000000);
        assertEq(esc.escrowBalance(id), 10_000000);
        vm.prank(client);
        esc.releaseMilestone(id, 0);
        assertEq(token.balanceOf(freelancer), 10_000000);
        (uint256 c, uint256 paid, , ) = _history(freelancer);
        assertEq(c, 1);
        assertEq(paid, 10_000000);
    }

    function testMilestoneMinimumMixedBatchReverts() public {
        // Satu milestone debu di antara yang besar menolak SELURUH escrow —
        // tidak ada escrow setengah jadi dengan milestone debu di dalamnya.
        uint256[] memory amounts = new uint256[](2);
        amounts[0] = M1;
        amounts[1] = 999_999; // 0,999999 tUSD8 — 1 unit di bawah minimum
        vm.prank(client);
        vm.expectRevert("AmanBayar: milestone below minimum");
        esc.createEscrow(freelancer, arbitrator, address(token), amounts, _deadlines(), 0);
        assertEq(token.balanceOf(address(esc)), 0);
    }

    // ---- Putaran 6 (8 Des 2026): arbitratorAccept
    //      (rekomendasi Hermes R5 #3) ----

    function testDisputeBeforeArbitratorAcceptReverts() public {
        // Arbiter belum menerima peran: sengketa TIDAK bisa dibuka — baik
        // oleh klien maupun freelancer. Dana tetap terkunci, milestone tetap
        // Locked; jalan keluarnya arbiter menerima, atau klien membatalkan
        // escrow yang belum disentuh (tes di bawah).
        uint256 id = _create();
        vm.prank(client);
        vm.expectRevert("AmanBayar: arbitrator not accepted");
        esc.raiseDispute(id, 0);
        vm.prank(freelancer);
        vm.expectRevert("AmanBayar: arbitrator not accepted");
        esc.raiseDispute(id, 0);
        assertEq(esc.escrowBalance(id), M1 + M2);
        (, , AmanBayar.MilestoneState st) = esc.getMilestone(id, 0);
        assertEq(uint256(st), uint256(AmanBayar.MilestoneState.Locked));
    }

    function testArbitratorAcceptThenDisputeFlowWorks() public {
        // Setelah accept, alur sengketa normal jalan penuh: sengketa dibuka,
        // arbiter memutus untuk freelancer, dana cair + kwitansi tercatat.
        uint256 id = _create();
        vm.expectEmit(true, true, false, false, address(esc));
        emit AmanBayar.ArbitrationAccepted(id, arbitrator);
        vm.prank(arbitrator);
        esc.acceptArbitration(id);
        (,,,,, , , bool arbAccepted, , ) = esc.escrows(id);
        assertTrue(arbAccepted);
        vm.prank(client);
        esc.raiseDispute(id, 1);
        vm.prank(arbitrator);
        esc.resolveDispute(id, 1, true);
        assertEq(token.balanceOf(freelancer), M2);
        (uint256 c, uint256 paid, , ) = _history(freelancer);
        assertEq(c, 1);
        assertEq(paid, M2);
    }

    function testArbitratorAcceptOnlyArbitrator() public {
        // Bukan-arbiter tidak bisa menerima peran — klien, freelancer,
        // maupun alamat acak ditolak dengan pesan jelas.
        uint256 id = _create();
        vm.prank(client);
        vm.expectRevert("AmanBayar: only arbitrator");
        esc.acceptArbitration(id);
        vm.prank(freelancer);
        vm.expectRevert("AmanBayar: only arbitrator");
        esc.acceptArbitration(id);
        vm.prank(address(0xBEEF));
        vm.expectRevert("AmanBayar: only arbitrator");
        esc.acceptArbitration(id);
        (,,,,, , , bool arbAccepted, , ) = esc.escrows(id);
        assertFalse(arbAccepted);
    }

    function testDoubleArbitratorAcceptReverts() public {
        uint256 id = _create();
        vm.prank(arbitrator);
        esc.acceptArbitration(id);
        vm.prank(arbitrator);
        vm.expectRevert("AmanBayar: already accepted");
        esc.acceptArbitration(id);
    }

    function testResolveBeforeArbitratorAcceptReverts() public {
        // Pertahanan lapis kedua di resolveDispute: walau tidak ada sengketa
        // yang bisa dibuka sebelum accept, arbiter yang memanggil resolve
        // tanpa accept tetap ditolak "arbitrator not accepted" (bukan
        // "not disputed") — tidak ada jalur fee ke arbiter yang belum menerima.
        uint256 id = _create();
        vm.prank(arbitrator);
        vm.expectRevert("AmanBayar: arbitrator not accepted");
        esc.resolveDispute(id, 0, true);
        assertEq(token.balanceOf(arbitrator), 0);
    }

    function testReleaseAndClaimWorkBeforeArbitratorAccept() public {
        // Kunci arbitrase tidak memblokir alur normal: rilis oleh klien dan
        // klaim pasca-deadline oleh freelancer tetap jalan walau arbiter
        // belum menerima — hanya sengketa yang terkunci.
        uint256 id = _create();
        vm.prank(client);
        esc.releaseMilestone(id, 0);
        assertEq(token.balanceOf(freelancer), M1);
        vm.warp(block.timestamp + 7 days + 1);
        vm.prank(freelancer);
        esc.claimExpired(id, 1);
        assertEq(token.balanceOf(freelancer), M1 + M2);
        assertEq(esc.escrowBalance(id), 0);
    }

    function testCancelWorksBeforeArbitratorAccept() public {
        // Arbiter yang tidak pernah menerima bukan jalan buntu: klien masih
        // bisa membatalkan escrow yang belum disentuh dan mendapat refund
        // penuh, lalu membuat escrow baru dengan arbiter yang responsif.
        uint256 id = _create();
        uint256 before = token.balanceOf(client);
        vm.prank(client);
        esc.cancelEscrow(id);
        assertEq(token.balanceOf(client), before + M1 + M2);
        assertEq(esc.escrowBalance(id), 0);
    }

    // ---- Putaran 7 (8 Des 2026): freelancer/arbiter != address(this)
    //      (temuan LOW probe penulis R5 §3.1 + §3.3) ----

    function testCreateFreelancerIsContractReverts() public {
        // Freelancer = alamat kontrak AmanBayar sendiri: payout ke kontrak
        // terkunci selamanya (tidak ada sweep) — ditolak di createEscrow.
        vm.prank(client);
        vm.expectRevert("AmanBayar: freelancer is contract");
        esc.createEscrow(address(esc), arbitrator, address(token), _amounts(), _deadlines(), 0);
        assertEq(token.balanceOf(address(esc)), 0);
    }

    function testCreateArbitratorIsContractReverts() public {
        // Arbiter = alamat kontrak: kontrak tidak bisa memanggil
        // resolveDispute, sengketa hanya selesai lewat timeout — ditolak.
        vm.prank(client);
        vm.expectRevert("AmanBayar: arbitrator is contract");
        esc.createEscrow(freelancer, address(esc), address(token), _amounts(), _deadlines(), 0);
        assertEq(token.balanceOf(address(esc)), 0);
    }

    function testNormalEscrowStillWorksAfterR7Guards() public {
        // Penjaga baru tidak mengubah alur normal: escrow dibuat, freelancer
        // menerima, kedua milestone dibayar penuh (rilis + klaim).
        uint256 id = _create();
        vm.prank(freelancer);
        esc.freelancerAccept(id);
        vm.prank(client);
        esc.releaseMilestone(id, 0);
        vm.warp(block.timestamp + 7 days + 1);
        vm.prank(freelancer);
        esc.claimExpired(id, 1);
        assertEq(token.balanceOf(freelancer), M1 + M2);
        assertEq(esc.escrowBalance(id), 0);
        assertEq(token.balanceOf(address(esc)), 0);
    }

    function testDisputeFlowStillWorksAfterR7Guards() public {
        // Alur sengketa penuh tetap jalan: accept arbiter, sengketa dibuka,
        // arbiter memutus untuk freelancer — dana cair + kwitansi tercatat.
        uint256 id = _create();
        _acceptArb(id);
        vm.prank(client);
        esc.raiseDispute(id, 1);
        vm.prank(arbitrator);
        esc.resolveDispute(id, 1, true);
        assertEq(token.balanceOf(freelancer), M2);
        (uint256 c, uint256 paid, , ) = _history(freelancer);
        assertEq(c, 1);
        assertEq(paid, M2);
    }
}
