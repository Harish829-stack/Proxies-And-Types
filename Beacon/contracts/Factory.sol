// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
import "./Proxy.sol";

interface IVault {
    function initialize(address owner, string memory name) external;
}

contract VaultFactory {

    // ─── State ────────────────────────────────────────────────
    address public beacon;
    address public owner;

    // Track all deployed vaults
    address[] public allVaults;
    mapping(address => address[]) public userVaults; // user → their vaults

    // ─── Events ───────────────────────────────────────────────
    event VaultCreated(
        address indexed user,
        address indexed vault,
        string name,
        uint256 index
    );

    constructor(address _beacon) {
        beacon = _beacon;
        owner = msg.sender;
    }

    // ─── Deploy a new BeaconProxy for a user ──────────────────
    // Each call deploys a fresh proxy pointing to the same beacon.
    // Each proxy gets its own storage (independent state).
    function createVault(string memory name) external returns (address vault) {

        // Encode initialize() call for this specific user
        bytes memory initData = abi.encodeWithSignature(
            "initialize(address,string)",
            msg.sender,
            name
        );

        // Deploy new BeaconProxy
        // In production use CREATE2 for deterministic addresses
        BeaconProxy proxy = new BeaconProxy(beacon, initData);
        vault = address(proxy);

        allVaults.push(vault);
        userVaults[msg.sender].push(vault);

        emit VaultCreated(msg.sender, vault, name, allVaults.length - 1);
    }

    function getUserVaults(address user) external view returns (address[] memory) {
        return userVaults[user];
    }

    function getTotalVaults() external view returns (uint256) {
        return allVaults.length;
    }
}

