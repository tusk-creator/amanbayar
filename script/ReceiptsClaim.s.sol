// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Script.sol";
import "../src/AmanBayar.sol";

/// Re-run Kwitansi Kerja dari chain, langkah 2 dari 2 (putaran 4).
/// Klaim milestone 2 pasca-deadline ("klien hilang") lalu cetak workHistory
/// akhir. JALANKAN SETELAH script/Receipts.s.sol, dengan waktu anvil
/// dimajukan dulu (vm.warp tidak berlaku untuk transaksi broadcast):
///   cast rpc evm_increaseTime 604801 --rpc-url http://127.0.0.1:8555
///   cast rpc evm_mine --rpc-url http://127.0.0.1:8555
///   AMANBAYAR_ADDR=0x... forge script script/ReceiptsClaim.s.sol --rpc-url http://127.0.0.1:8555 --broadcast --legacy
/// (AMANBAYAR_ADDR = alamat yang dicetak langkah 1; escrow id 0.)
/// Hasil akhir yang diharapkan: selesai 2, total dibayar 150000000
/// (150 tUSD8), tepat waktu 1, sengketa 0.
/// Anvil test keys only — never use these anywhere real.
contract ReceiptsClaim is Script {
    uint256 constant FREELANCER_KEY = 0x5de4111afa1a4b94908f83103eb1f1706367c2e68ca870fc3fb9a804cdab365a;
    address constant FREELANCER = 0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC;

    function run() external {
        address addr = vm.envAddress("AMANBAYAR_ADDR");
        AmanBayar esc = AmanBayar(addr);

        vm.startBroadcast(FREELANCER_KEY);
        esc.claimExpired(0, 1);
        vm.stopBroadcast();

        (uint256 completed, uint256 totalPaid, uint256 onTimeCount, uint256 disputeCount) =
            esc.workHistory(FREELANCER);
        console.log("=== Kwitansi Kerja freelancer (akhir, setelah klaim) ===");
        console.log("Milestone selesai:", completed);
        console.log("Total dibayar (tUSD8 smallest units):", totalPaid);
        console.log("Tepat waktu:", onTimeCount);
        console.log("Sempat disengketakan:", disputeCount);
        console.log("Cek ulang di explorer: cari event WorkReceipt dari kontrak di atas.");
    }
}
