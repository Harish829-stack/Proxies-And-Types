// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
import "./ImpV1.sol";

contract VaultImplementationV2 is VaultImplementation {
    // New variables at end
    uint256 public withdrawalFee; // slot 5
    bool public paused; // slot 6
    bool private migratedV2; // slot 7

    error AlreadyMigrated();
    error ContractPaused();
    event MigratedToV2(uint256 fee);

    // Note: No upgradeTo() here — beacon handles upgrades!
    // This is cleaner than UUPS where every impl needs upgradeTo()

    // Per-vault migration — each vault owner calls this independently
    // OR protocol can batch call this after beacon upgrade
    function initializeV2(uint256 _fee) external {
        if (msg.sender != owner) revert NotOwner();
        if (migratedV2) revert AlreadyMigrated();
        migratedV2 = true;
        withdrawalFee = _fee;
        emit MigratedToV2(_fee);
    }

    modifier whenNotPaused() {
        if (paused) revert ContractPaused();
        _;
    }

    function pause() external {
        if (msg.sender != owner) revert NotOwner();
        paused = true;
    }

    function unpause() external {
        if (msg.sender != owner) revert NotOwner();
        paused = false;
    }

    function getVersion2() external pure returns (string memory) {
        return "V2";
    }
}
