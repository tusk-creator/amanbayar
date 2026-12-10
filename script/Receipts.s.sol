// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Script.sol";
import "../src/AmanBayar.sol";

/// Re-run Kwitansi Kerja dari chain, langkah 1 dari 2 (putaran 4).
/// Jalankan alur di fork Aevum, lalu baca workHistory dari kontrak dan
/// cetak ringkasannya — bukti yang bisa dicek ulang siapa pun tanpa percaya README.
///   anvil --fork-url https://rpc-test.qday.info --hardfork shanghai --chain-id 440050 --port 8555
///   forge script script/Receipts.s.sol --rpc-url http://127.0.0.1:8555 --broadcast --legacy
/// Lalu langkah 2 (klaim pasca-deadline) di script/ReceiptsClaim.s.sol —
/// klaim butuh waktu chain maju, dan vm.warp TIDAK berlaku untuk transaksi
/// broadcast (keterbatasan forge script yang diketahui), jadi waktu anvil
/// dimajukan manual di antara kedua skrip (lihat ReceiptsClaim.s.sol).
/// Anvil test keys only — never use these anywhere real.
contract Receipts is Script {
    address constant TUSD8 = 0x456569838f1d43009A91ebA4263147Afd7233483;
    uint256 constant CLIENT_KEY = 0x59c6995e998f97a5a0044966f0945389dc9e86dae88c7a8412f4603b6b78690d;
    uint256 constant FREELANCER_KEY = 0x5de4111afa1a4b94908f83103eb1f1706367c2e68ca870fc3fb9a804cdab365a;
    address constant FREELANCER = 0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC;
    address constant ARBITRATOR = 0x90F79bf6EB2c4f870365E785982E1f101E93b906;

    function run() external {
        vm.startBroadcast(CLIENT_KEY);
        AmanBayar esc = new AmanBayar();
        console.log("AmanBayar deployed at:", address(esc));

        IERC20(TUSD8).approve(address(esc), type(uint256).max);
        uint256[] memory amounts = new uint256[](2);
        amounts[0] = 100_000000; // 100 tUSD8 — milestone 1: desain
        amounts[1] = 50_000000; // 50 tUSD8 — milestone 2: revisi + serah terima
        uint256[] memory deadlines = new uint256[](2);
        deadlines[0] = block.timestamp + 1 days;
        deadlines[1] = block.timestamp + 7 days;
        uint256 id = esc.createEscrow(FREELANCER, ARBITRATOR, TUSD8, amounts, deadlines, 0);
        console.log("Escrow id:", id);
        vm.stopBroadcast();

        // Freelancer menerima setelah melihat dana terkunci, lalu klien merilis
        // milestone 1 tepat waktu (kwitansi 1: onTime = true).
        vm.startBroadcast(FREELANCER_KEY);
        esc.freelancerAccept(id);
        vm.stopBroadcast();
        vm.startBroadcast(CLIENT_KEY);
        esc.releaseMilestone(id, 0);
        vm.stopBroadcast();

        (uint256 completed, uint256 totalPaid, uint256 onTimeCount, uint256 disputeCount) =
            esc.workHistory(FREELANCER);
        console.log("=== Kwitansi Kerja freelancer (setelah rilis milestone 1) ===");
        console.log("Milestone selesai:", completed);
        console.log("Total dibayar (tUSD8 smallest units):", totalPaid);
        console.log("Tepat waktu:", onTimeCount);
        console.log("Sempat disengketakan:", disputeCount);
        console.log("Lanjut ke langkah 2: majukan waktu anvil 7 hari + 1 detik, lalu jalankan script/ReceiptsClaim.s.sol");
    }
}
