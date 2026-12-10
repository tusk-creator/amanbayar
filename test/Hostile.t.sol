// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import "./AmanBayar.t.sol";

/// "Coba Bobol AmanBayar" — korpus hostile putaran 4 (6 Des 2026).
/// Pola: bukti keamanan = korpus serangan yang bisa di-re-run siapa pun
/// dari chain (bukan klaim "kami aman"). Tiap serangan di bawah HARUS gagal.
/// Re-run: forge test --match-contract HostileTest
/// Serangan ditulis ulang untuk escrow — bukan salinan korpus proyek lain.
contract HostileTest is Test {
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
        vm.prank(client);
        id = esc.createEscrow(freelancer, arbitrator, address(token), _amounts(), _deadlines(), 0);
    }

    /// (a) Cancel sepihak setelah freelancer menerima — rug-pull putaran 3.
    function testHostileCancelAfterAccept() public {
        uint256 id = _create();
        vm.prank(freelancer);
        esc.freelancerAccept(id);
        vm.prank(client);
        vm.expectRevert("AmanBayar: cancel needs freelancer approval");
        esc.cancelEscrow(id);
        assertEq(esc.escrowBalance(id), M1 + M2);
        console.log("HOSTILE cancel-setelah-accept: DITOLAK");
    }

    /// (b) Front-run klaim dengan sengketa pasca-deadline.
    function testHostileLateDisputeFrontRun() public {
        uint256 id = _create();
        vm.prank(arbitrator);
        esc.acceptArbitration(id);
        vm.warp(block.timestamp + 1 days + 1);
        vm.prank(client);
        esc.raiseDispute(id, 0);
        vm.prank(freelancer);
        esc.claimExpired(id, 0);
        assertEq(token.balanceOf(freelancer), M1);
        console.log("HOSTILE front-run-klaim: DITOLAK");
    }

    /// (c) Arbiter = klien (arbiter yang memutus untuk dirinya sendiri).
    function testHostileArbitratorIsClient() public {
        vm.prank(client);
        vm.expectRevert("AmanBayar: arbitrator is client");
        esc.createEscrow(freelancer, client, address(token), _amounts(), _deadlines(), 0);
        assertEq(token.balanceOf(address(esc)), 0);
        console.log("HOSTILE arbiter-adalah-klien: DITOLAK");
    }

    /// (d) Rilis ganda milestone yang sama.
    function testHostileDoubleRelease() public {
        uint256 id = _create();
        vm.prank(client);
        esc.releaseMilestone(id, 0);
        vm.prank(client);
        vm.expectRevert("AmanBayar: not locked");
        esc.releaseMilestone(id, 0);
        assertEq(token.balanceOf(freelancer), M1);
        console.log("HOSTILE rilis-ganda: DITOLAK");
    }

    /// (e) Klaim sebelum deadline.
    function testHostileClaimBeforeDeadline() public {
        uint256 id = _create();
        vm.prank(freelancer);
        vm.expectRevert("AmanBayar: deadline not passed");
        esc.claimExpired(id, 0);
        assertEq(token.balanceOf(freelancer), 0);
        console.log("HOSTILE klaim-sebelum-deadline: DITOLAK");
    }

    /// (f) Token tanpa return bool (gaya USDT lama) — transfer harus tetap jalan.
    function testHostileNoReturnToken() public {
        MockNoReturnToken noRet = new MockNoReturnToken();
        noRet.mint(client, 1_000_000000);
        vm.prank(client);
        noRet.approve(address(esc), type(uint256).max);
        vm.prank(client);
        uint256 id = esc.createEscrow(freelancer, arbitrator, address(noRet), _amounts(), _deadlines(), 0);
        vm.prank(client);
        esc.releaseMilestone(id, 0);
        assertEq(noRet.balanceOf(freelancer), M1);
        console.log("HOSTILE token-tanpa-return-bool: DITOLAK");
    }

    /// (g) Token fee-on-transfer — escrow harus menolaknya di funding.
    function testHostileFeeOnTransfer() public {
        MockFeeToken feeTok = new MockFeeToken();
        feeTok.mint(client, 1_000_000000);
        vm.prank(client);
        feeTok.approve(address(esc), type(uint256).max);
        vm.prank(client);
        vm.expectRevert("AmanBayar: fee-on-transfer token");
        esc.createEscrow(freelancer, arbitrator, address(feeTok), _amounts(), _deadlines(), 0);
        assertEq(feeTok.balanceOf(address(esc)), 0);
        console.log("HOSTILE token-fee-on-transfer: DITOLAK");
    }

    /// (h) Arbiter menghilang — sengketa tanpa putusan (putaran 5).
    /// Dana TIDAK stuck selamanya: setelah deadline + 14 hari, freelancer
    /// bisa klaim lewat timeout. Ini bukan serangan yang harus gagal, tapi
    /// jalan keluar yang harus ADA — korpus hostile mencatatnya supaya
    /// regresi (timeout dihapus) ketahuan di sini.
    function testHostileArbitratorDisappears() public {
        uint256 id = _create();
        vm.prank(arbitrator);
        esc.acceptArbitration(id);
        vm.prank(client);
        esc.raiseDispute(id, 0);
        // Arbiter diam 15 hari: deadline (1 hari) sudah lewat DAN 14 hari
        // sejak sengketa sudah lewat — jalan keluar timeout SUDAH terbuka.
        vm.warp(block.timestamp + 15 days);
        vm.prank(freelancer);
        esc.claimDisputeTimeout(id, 0);
        assertEq(token.balanceOf(freelancer), M1);
        assertEq(esc.escrowBalance(id), M2);
        console.log("HOSTILE arbiter-menghilang: DITOLAK (dana tidak stuck - timeout 14 hari)");
    }

    /// (i) Sengketa ke arbiter yang tidak pernah menerima peran (putaran 6).
    /// Arbiter ditunjuk tanpa persetujuan lalu menghilang sebelum sengketa:
    /// sengketa TIDAK bisa dibuka — pihak yang bersengketa tidak terjebak
    /// menunggu arbiter hantu; jalan keluarnya arbiter menerima, atau
    /// klien membatalkan escrow yang belum disentuh (refund penuh).
    function testHostileDisputeToUnresponsiveArbitrator() public {
        uint256 id = _create();
        // Arbiter tidak pernah memanggil acceptArbitration.
        vm.prank(client);
        vm.expectRevert("AmanBayar: arbitrator not accepted");
        esc.raiseDispute(id, 0);
        // Arbiter juga tidak bisa dibayar fee apa pun sebelum menerima.
        vm.prank(arbitrator);
        vm.expectRevert("AmanBayar: arbitrator not accepted");
        esc.resolveDispute(id, 0, true);
        assertEq(token.balanceOf(arbitrator), 0);
        // Jalan keluar tetap ada: batal + refund penuh, tanpa arbiter.
        uint256 before = token.balanceOf(client);
        vm.prank(client);
        esc.cancelEscrow(id);
        assertEq(token.balanceOf(client), before + M1 + M2);
        console.log("HOSTILE sengketa-ke-arbiter-tak-merespons: DITOLAK");
    }

    /// (j) Freelancer/arbiter = alamat kontrak itu sendiri (putaran 7).
    /// Klien salah isi alamat: payout ke kontrak terkunci selamanya (tidak
    /// ada sweep), dan arbiter-kontrak tidak bisa memutus sengketa.
    /// Keduanya DITOLAK di createEscrow — escrow tidak pernah dibuat.
    function testHostilePartyIsContractItself() public {
        vm.prank(client);
        vm.expectRevert("AmanBayar: freelancer is contract");
        esc.createEscrow(address(esc), arbitrator, address(token), _amounts(), _deadlines(), 0);
        vm.prank(client);
        vm.expectRevert("AmanBayar: arbitrator is contract");
        esc.createEscrow(freelancer, address(esc), address(token), _amounts(), _deadlines(), 0);
        assertEq(token.balanceOf(address(esc)), 0);
        console.log("HOSTILE pihak-adalah-kontrak: DITOLAK");
    }
}
