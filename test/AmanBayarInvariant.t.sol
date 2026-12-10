// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import "./AmanBayar.t.sol";

/// Invariant campaign putaran 4 (6 Des 2026) — pola Aevum Clearing House.
/// Handler acak menjalankan alur escrow lengkap; tiga invariant diperiksa
/// di akhir setiap run. Re-run: forge test --match-contract AmanBayarInvariantTest
contract AmanBayarHandler is Test {
    AmanBayar public esc;
    MockUSD8 public token;

    address public client = address(0xC11E);
    address public freelancer = address(0xFEEE);
    address public arbitrator = address(0xA881);

    uint256[] public escrowIds;
    uint256 public totalFunded; // total tUSD8 yang pernah dikunci
    // Putaran 5: yang dilacak di sini HANYA payout yang tercatat sebagai
    // kwitansi (milestone >= MIN_RECEIPT_AMOUNT di kontrak) — jadi invariant
    // "kwitansi == payout" memeriksa kwitansi terhadap payout yang
    // dikwitansikan, bukan terhadap semua transfer (debu tetap dibayar
    // tapi tidak mendapat kwitansi).
    uint256 public totalPaidToFreelancer; // total kwitansi (termasuk via sengketa, setelah fee)
    uint256 public paidMilestones; // jumlah milestone yang berk kwitansi

    constructor() {
        esc = new AmanBayar();
        token = new MockUSD8();
        token.mint(client, 100_000_000000);
        vm.prank(client);
        token.approve(address(esc), type(uint256).max);
    }

    function create(uint256 seed) external {
        uint256 n = (seed % 3) + 1; // 1..3 milestone
        uint256[] memory amounts = new uint256[](n);
        uint256[] memory deadlines = new uint256[](n);
        uint256 total;
        for (uint256 i = 0; i < n; i++) {
            amounts[i] = 1_000000 + ((seed >> (i * 8)) % 50) * 1_000000;
            deadlines[i] = block.timestamp + 1 days + (i * 1 days);
            total += amounts[i];
        }
        vm.prank(client);
        uint256 id = esc.createEscrow(freelancer, arbitrator, address(token), amounts, deadlines, 0);
        escrowIds.push(id);
        totalFunded += total;
    }

    function accept(uint256 seed) external {
        if (escrowIds.length == 0) return;
        uint256 id = escrowIds[seed % escrowIds.length];
        vm.prank(freelancer);
        try esc.freelancerAccept(id) {} catch {}
    }

    function acceptArb(uint256 seed) external {
        // Putaran 6: tanpa accept ini, dispute/resolve selalu revert dan
        // jalur sengketa tidak pernah terjangkau fuzzer.
        if (escrowIds.length == 0) return;
        uint256 id = escrowIds[seed % escrowIds.length];
        vm.prank(arbitrator);
        try esc.acceptArbitration(id) {} catch {}
    }

    function release(uint256 seed) external {
        if (escrowIds.length == 0) return;
        uint256 id = escrowIds[seed % escrowIds.length];
        uint256 n = esc.milestoneCount(id);
        if (n == 0) return;
        uint256 i = seed % n;
        (uint256 amt, , AmanBayar.MilestoneState st) = esc.getMilestone(id, i);
        if (st != AmanBayar.MilestoneState.Locked) return;
        uint256 before = token.balanceOf(freelancer);
        vm.prank(client);
        try esc.releaseMilestone(id, i) {
            if (amt >= esc.MIN_RECEIPT_AMOUNT()) {
                totalPaidToFreelancer += token.balanceOf(freelancer) - before;
                paidMilestones += 1;
            }
        } catch {}
    }

    function claim(uint256 seed) external {
        if (escrowIds.length == 0) return;
        uint256 id = escrowIds[seed % escrowIds.length];
        uint256 n = esc.milestoneCount(id);
        if (n == 0) return;
        uint256 i = seed % n;
        vm.warp(block.timestamp + 1 days);
        uint256 before = token.balanceOf(freelancer);
        (uint256 amt, , ) = esc.getMilestone(id, i);
        vm.prank(freelancer);
        try esc.claimExpired(id, i) {
            if (amt >= esc.MIN_RECEIPT_AMOUNT()) {
                totalPaidToFreelancer += token.balanceOf(freelancer) - before;
                paidMilestones += 1;
            }
        } catch {}
    }

    function dispute(uint256 seed) external {
        if (escrowIds.length == 0) return;
        uint256 id = escrowIds[seed % escrowIds.length];
        uint256 n = esc.milestoneCount(id);
        if (n == 0) return;
        uint256 i = seed % n;
        address who = (seed % 2 == 0) ? client : freelancer;
        vm.prank(who);
        try esc.raiseDispute(id, i) {} catch {}
    }

    function resolve(uint256 seed) external {
        if (escrowIds.length == 0) return;
        uint256 id = escrowIds[seed % escrowIds.length];
        uint256 n = esc.milestoneCount(id);
        if (n == 0) return;
        uint256 i = seed % n;
        bool payFree = (seed % 2 == 0);
        uint256 before = token.balanceOf(freelancer);
        (uint256 amt, , ) = esc.getMilestone(id, i);
        vm.prank(arbitrator);
        try esc.resolveDispute(id, i, payFree) {
            if (payFree && amt >= esc.MIN_RECEIPT_AMOUNT()) {
                totalPaidToFreelancer += token.balanceOf(freelancer) - before;
                paidMilestones += 1;
            }
        } catch {}
    }

    function cancel(uint256 seed) external {
        if (escrowIds.length == 0) return;
        uint256 id = escrowIds[seed % escrowIds.length];
        vm.prank(client);
        try esc.cancelEscrow(id) {} catch {}
    }

    function approveCancel(uint256 seed) external {
        if (escrowIds.length == 0) return;
        uint256 id = escrowIds[seed % escrowIds.length];
        vm.prank(freelancer);
        try esc.approveCancel(id) {} catch {}
    }

    function totalLockedSum() public view returns (uint256 sum) {
        for (uint256 i = 0; i < escrowIds.length; i++) {
            sum += esc.escrowBalance(escrowIds[i]);
        }
    }
}

contract AmanBayarInvariantTest is Test {
    AmanBayarHandler public handler;

    function setUp() public {
        handler = new AmanBayarHandler();
        targetContract(address(handler));
    }

    /// Saldo token kontrak tidak pernah kurang dari total yang masih terkunci.
    function invariant_contractNeverUnderfunded() public view {
        assertGe(handler.token().balanceOf(address(handler.esc())), handler.totalLockedSum());
    }

    /// Kwitansi tidak pernah melebihi payout yang dikwitansikan: totalPaid
    /// di workHistory sama dengan total payout milestone >= ambang yang
    /// benar-benar diterima freelancer (putaran 5: debu tidak mendapat kwitansi).
    function invariant_receiptsMatchPayouts() public view {
        (, uint256 paid, , ) = handler.esc().workHistory(handler.freelancer());
        assertEq(paid, handler.totalPaidToFreelancer());
    }

    /// Jumlah kwitansi sama dengan jumlah milestone yang dibayar dan dikwitansikan.
    function invariant_receiptCountMatchesPaidMilestones() public view {
        (uint256 completed, , , ) = handler.esc().workHistory(handler.freelancer());
        assertEq(completed, handler.paidMilestones());
    }

    /// Dana tidak hilang: terkunci + dibayar ke freelancer + refund ke klien
    /// + fee arbiter (0 di campaign ini) == total yang pernah dikunci.
    function invariant_fundsConserved() public view {
        uint256 locked = handler.totalLockedSum();
        uint256 freelancerBal = handler.token().balanceOf(handler.freelancer());
        // Refund ke klien = saldo klien sekarang - (saldo awal - total yang dikunci).
        uint256 backToClient = handler.token().balanceOf(handler.client()) - (100_000_000000 - handler.totalFunded());
        assertEq(handler.totalFunded(), locked + freelancerBal + backToClient);
    }
}
