// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// The beacon is the single source of truth for implementation address.
// All proxies call this to find out where to delegatecall.
// Only the admin/owner can change it.

contract Beacon {

    // ─── State ────────────────────────────────────────────────
    address public implementation;
    address public owner;

    // ─── Errors ───────────────────────────────────────────────
    error NotOwner();
    error ZeroAddress();
    error NotAContract();

    // ─── Events ───────────────────────────────────────────────
    event Upgraded(address indexed oldImpl, address indexed newImpl);
    event OwnershipTransferred(address oldOwner, address newOwner);

    // ─── Constructor ──────────────────────────────────────────
    constructor(address _implementation) {
        if (_implementation == address(0)) revert ZeroAddress();
        if (_implementation.code.length == 0) revert NotAContract();
        owner = msg.sender;
        implementation = _implementation;
    }

    // ─── The ONE function that upgrades ALL proxies ────────────
    // Call this once → every BeaconProxy pointing here
    // immediately starts using the new implementation.
    function upgradeTo(address newImplementation) external {
        if (msg.sender != owner) revert NotOwner();
        if (newImplementation == address(0)) revert ZeroAddress();
        if (newImplementation.code.length == 0) revert NotAContract();

        address old = implementation;
        implementation = newImplementation;
        emit Upgraded(old, newImplementation);
    }

    function transferOwnership(address newOwner) external {
        if (msg.sender != owner) revert NotOwner();
        if (newOwner == address(0)) revert ZeroAddress();
        emit OwnershipTransferred(owner, newOwner);
        owner = newOwner;
    }
}