// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Script.sol";
import "../src/AmanBayar.sol";

/// Demo on a local fork of Aevum (chain 440050) with the REAL tUSD8.
/// Anvil test keys only — never use these anywhere real.
///   CLIENT     = anvil account 1 (0x70997970C51812dc3A010C7d01b50e0d17dc79C8)
///   FREELANCER = anvil account 2 (0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC)
///   ARBITRATOR = anvil account 3 (0x90F79bf6EB2c4f870365E785982E1f101E93b906)
/// Run:
///   anvil --fork-url https://rpc-test.qday.info --hardfork shanghai --chain-id 440050 --port 8555
///   forge script script/Demo.s.sol --rpc-url http://127.0.0.1:8555 --broadcast --legacy
contract Demo is Script {
    address constant TUSD8 = 0x456569838f1d43009A91ebA4263147Afd7233483;
    // Anvil account 1 — on the fork it already holds real tUSD8 from testnet
    // state (9,027 tUSD8 at fork block 4,791,769), so no faucet is needed here.
    uint256 constant CLIENT_KEY = 0x59c6995e998f97a5a0044966f0945389dc9e86dae88c7a8412f4603b6b78690d;
    // Anvil account 3 (terverifikasi: cast wallet address -> 0x90F79bf6EB2c4f870365E785982E1f101E93b906).
    uint256 constant ARBITRATOR_KEY = 0x7c852118294e51e653712a81e05800f419141751be58f605c371e15141b007a6;
    address constant FREELANCER = 0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC;
    address constant ARBITRATOR = 0x90F79bf6EB2c4f870365E785982E1f101E93b906;

    function run() external {
        address client = vm.addr(CLIENT_KEY);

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
        console.log("Locked in escrow (tUSD8 smallest units):", esc.escrowBalance(id));
        vm.stopBroadcast();

        // Putaran 6: arbiter menerima peran secara eksplisit — sebelum ini,
        // sengketa tidak bisa dibuka dan arbiter tidak bisa dibayar fee.
        vm.startBroadcast(ARBITRATOR_KEY);
        esc.acceptArbitration(id);
        console.log("Arbitrator accepted escrow:", id);
        vm.stopBroadcast();
    }
}
