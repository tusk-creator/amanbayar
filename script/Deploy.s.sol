// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Script.sol";
import "../src/AmanBayar.sol";

/// Deploy AmanBayar to Aevum testnet (44005) or a local fork of it (440050).
/// Usage (fork, no real funds needed):
///   anvil --fork-url https://rpc-test.qday.info --hardfork shanghai --chain-id 440050 --port 8555
///   forge script script/Deploy.s.sol --rpc-url http://127.0.0.1:8555 --broadcast --legacy
/// Usage (real Aevum testnet — deployer needs tQDAY from the faucet first):
///   forge script script/Deploy.s.sol --rpc-url https://rpc-test.qday.info --broadcast --legacy --account aevum-deployer
contract Deploy is Script {
    function run() external returns (AmanBayar deployed) {
        vm.startBroadcast();
        deployed = new AmanBayar();
        vm.stopBroadcast();
        console.log("AmanBayar deployed at:", address(deployed));
    }
}
