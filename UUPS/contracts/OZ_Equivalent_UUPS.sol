// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// OpenZeppelin libraries handle all the complex proxy logic for us!
import "@openzeppelin/contracts/proxy/utils/Initializable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";

/**
 * @title OZ_Equivalent_UUPS
 * @dev This is the OpenZeppelin equivalent of your `Impl.sol` in the UUPS folder.
 * Notice how you don't need to write `ERC1967Slots`, `IERC1822Proxiable`, `proxiableUUID()`,
 * or the actual `upgradeTo` logic! OpenZeppelin provides all of that under the hood.
 */
contract OZ_ImplementationV1 is Initializable, UUPSUpgradeable, OwnableUpgradeable {
    
    // ─── State Variables ──────────────────────────────────────────
    uint256 public value;
    string public Implversion;

    event ValueChanged(uint256 newValue);

    // ─── Initialization (Base Setup) ──────────────────────────────
    
    /// @custom:oz-upgrades-unsafe-allow constructor
    constructor() {
        // Locks the logic contract so it can't be initialized directly (only via proxy)
        _disableInitializers();
    }

    function initialize(address initialOwner, string memory _version) public initializer {
        // Initialize OpenZeppelin base contracts
        __Ownable_init(initialOwner);
        
        Implversion = _version;
    }

    // ─── Custom Logic (Developer Customizable) ────────────────────

    function setValue(uint256 newValue) external {
        value = newValue;
        emit ValueChanged(newValue);
    }

    function version() external view returns (string memory) {
        return Implversion;
    }

    // ─── Upgrade Authorization (Developer Customizable) ───────────
    
    /**
     * @dev This is the ONLY proxy-related function developers must write when using OZ UUPS.
     * OpenZeppelin handles the actual `delegatecall` and storage slot updating.
     * We just provide the logic for WHO is allowed to upgrade (e.g., `onlyOwner`).
     */
    function _authorizeUpgrade(address newImplementation) internal override onlyOwner {}
}
