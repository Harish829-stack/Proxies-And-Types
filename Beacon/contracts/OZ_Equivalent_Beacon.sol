// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/proxy/utils/Initializable.sol";
import "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";

/**
 * @title OZ_Equivalent_Beacon
 * @dev This is the OpenZeppelin equivalent of your `ImpV1.sol` in the Beacon folder.
 * 
 * IMPORTANT: For Beacon patterns, the implementation contract DOES NOT handle the upgrade!
 * Therefore, you do not inherit `UUPSUpgradeable` or have an `_authorizeUpgrade` function here.
 * The upgrade logic is handled by the central `UpgradeableBeacon` contract.
 */
contract OZ_BeaconImplementation is Initializable, OwnableUpgradeable {
    
    // ─── State Variables ──────────────────────────────────────────
    uint256 public value;
    string public Implversion;

    event ValueChanged(uint256 newValue);

    // ─── Initialization (Base Setup) ──────────────────────────────
    
    /// @custom:oz-upgrades-unsafe-allow constructor
    constructor() {
        _disableInitializers();
    }

    function initialize(address initialOwner, string memory _version) public initializer {
        __Ownable_init(initialOwner);
        Implversion = _version;
    }

    // ─── Custom Logic (Developer Customizable) ────────────────────

    function setValue(uint256 newValue) external onlyOwner {
        value = newValue;
        emit ValueChanged(newValue);
    }

    function version() external view returns (string memory) {
        return Implversion;
    }
}

/* 
 * ──────────────────────────────────────────────────────────────────
 * WHERE IS THE BEACON PROXY AND FACTORY CODE?
 * ──────────────────────────────────────────────────────────────────
 * Unlike your custom code where you had to write `Beacon.sol` and `Proxy.sol` manually,
 * OpenZeppelin provides these fully audited out of the box!
 * 
 * You don't write new Solidity files for them. Instead, in your deployment script 
 * (or Factory contract), you simply import them directly from the library:
 * 
 * import "@openzeppelin/contracts/proxy/beacon/UpgradeableBeacon.sol";
 * import "@openzeppelin/contracts/proxy/beacon/BeaconProxy.sol";
 * 
 * Your Factory just does:
 * `new BeaconProxy(address(myBeacon), abi.encodeWithSelector(...))`
 */
