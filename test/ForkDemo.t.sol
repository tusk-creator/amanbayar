// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import "../src/AmanBayar.sol";

/// End-to-end demo against the REAL tUSD8 on a local fork of Aevum testnet.
/// Run: forge test --match-contract ForkDemoTest --fork-url https://rpc-test.qday.info
/// (or against a running fork: anvil --fork-url https://rpc-test.qday.info
///  --hardfork shanghai --chain-id 440050 --port 8555)
/// tUSD8: 0x456569838f1d43009A91ebA4263147Afd7233483, 6 decimals.
contract ForkDemoTest is Test {
    address constant TUSD8 = 0x456569838f1d43009A91ebA4263147Afd7233483;

    AmanBayar public esc;
    address client = address(0xC11E);
    address freelancer = address(0xFEEE);
    address arbitrator = address(0xA881);

    function setUp() public {
        vm.createSelectFork("https://rpc-test.qday.info");
        esc = new AmanBayar();
        // Give the client real tUSD8 on the fork (fork-only balances).
        deal(TUSD8, client, 1_000_000000);
        vm.prank(client);
        IERC20(TUSD8).approve(address(esc), type(uint256).max);
    }

    function testForkFullFlowWithRealTUSD8() public {
        uint256[] memory amounts = new uint256[](2);
        amounts[0] = 100_000000; // 100 tUSD8
        amounts[1] = 50_000000; // 50 tUSD8
        uint256[] memory deadlines = new uint256[](2);
        deadlines[0] = block.timestamp + 1 days;
        deadlines[1] = block.timestamp + 7 days;

        vm.prank(client);
        uint256 id = esc.createEscrow(freelancer, arbitrator, TUSD8, amounts, deadlines, 0);

        // The locked balance is visible on-chain BEFORE any work starts.
        assertEq(esc.escrowBalance(id), 150_000000);
        assertEq(IERC20(TUSD8).balanceOf(address(esc)), 150_000000);

        // Milestone 1: client accepts the work and releases it.
        vm.prank(client);
        esc.releaseMilestone(id, 0);
        assertEq(IERC20(TUSD8).balanceOf(freelancer), 100_000000);

        // Milestone 2: the client disappears — freelancer claims after deadline.
        vm.warp(block.timestamp + 7 days + 1);
        vm.prank(freelancer);
        esc.claimExpired(id, 1);
        assertEq(IERC20(TUSD8).balanceOf(freelancer), 150_000000);
        assertEq(esc.escrowBalance(id), 0);
        assertEq(IERC20(TUSD8).balanceOf(address(esc)), 0);

        // Kwitansi Kerja (putaran 4): milestone 0 dirilis tepat waktu,
        // milestone 1 diklaim setelah deadline — reputasi tercatat on-chain.
        (uint256 c, uint256 paid, uint256 onTime, uint256 disp) = esc.workHistory(freelancer);
        assertEq(c, 2);
        assertEq(paid, 150_000000);
        assertEq(onTime, 1);
        assertEq(disp, 0);
    }

    function testForkDisputeWithRealTUSD8() public {
        uint256[] memory amounts = new uint256[](1);
        amounts[0] = 100_000000;
        uint256[] memory deadlines = new uint256[](1);
        deadlines[0] = block.timestamp + 1 days;

        vm.prank(client);
        uint256 id = esc.createEscrow(freelancer, arbitrator, TUSD8, amounts, deadlines, 0);

        // Putaran 6: arbiter harus menerima peran dulu sebelum sengketa bisa dibuka.
        vm.prank(arbitrator);
        esc.acceptArbitration(id);

        vm.prank(freelancer);
        esc.raiseDispute(id, 0);
        uint256 clientBefore = IERC20(TUSD8).balanceOf(client);
        vm.prank(arbitrator);
        esc.resolveDispute(id, 0, false); // arbitrator sides with the client
        assertEq(IERC20(TUSD8).balanceOf(client), clientBefore + 100_000000);
        assertEq(IERC20(TUSD8).balanceOf(arbitrator), 0); // arbitrator never takes funds
        // Kwitansi Kerja (putaran 4): refund ke klien = freelancer tidak
        // dibayar, jadi tidak ada kwitansi sama sekali.
        (uint256 c, uint256 paid, uint256 onTime, uint256 disp) = esc.workHistory(freelancer);
        assertEq(c, 0);
        assertEq(paid, 0);
        assertEq(onTime, 0);
        assertEq(disp, 0);
    }
}
