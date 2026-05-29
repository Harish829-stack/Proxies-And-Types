// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

library ERC1967Slots {
    // keccak256("eip1967.proxy.implementation") - 1
    bytes32 internal constant IMPLEMENTATION_SLOT =
        0x360894A13BA1A3210667C828492DB98DCA3E2076CC3735A920A3CA505D382BBC;

    // keccak256("eip1967.proxy.admin") - 1
    bytes32 internal constant ADMIN_SLOT =
        0xb53127684a568b3173ae13b9f8a6016e243e63b6e8ee1178d6a717850b5d6103;

    function getImplementation() internal view returns (address impl) {
        bytes32 slot = IMPLEMENTATION_SLOT;

        assembly {
            impl := sload(slot)
        }
    }

    function setImplementation(address newImplementation) internal {
        bytes32 slot = IMPLEMENTATION_SLOT;

        assembly {
            sstore(slot, newImplementation)
        }
    }

    function getAdmin() internal view returns (address admin) {
        bytes32 slot = ADMIN_SLOT;

        assembly {
            admin := sload(slot)
        }
    }

    function setAdmin(address newAdmin) internal {
        bytes32 slot = ADMIN_SLOT;

        assembly {
            sstore(slot, newAdmin)
        }
    }
}

interface IERC1822Proxiable {
    function proxiableUUID() external view returns (bytes32);
}

contract ImplementationV1 is IERC1822Proxiable {
    uint256 public value;
    address public owner;
    string public Implversion;

    bool private initialized;

    event Upgraded(address implementation);
    event ValueChanged(uint256 newValue);

    modifier onlyOwner() {
        require(msg.sender == owner, "not owner");
        _;
    }

    modifier initializer() {
        require(!initialized, "already initialized");
        _;
        initialized = true;
    }

    function initialize(address _owner,string memory _version) external initializer {
        owner = _owner;
        Implversion= _version;
    }

    function setValue(uint256 newValue) external {
        value = newValue;

        emit ValueChanged(newValue);
    }

    function version() external view returns (string memory) {
        return Implversion;
    }

    function upgradeTo(address newImplementation) external onlyOwner {
        require(newImplementation.code.length > 0, "not contract");

        bytes32 slot = IERC1822Proxiable(newImplementation).proxiableUUID();

        require(slot == ERC1967Slots.IMPLEMENTATION_SLOT, "unsupported uuid");

        ERC1967Slots.setImplementation(newImplementation);

        emit Upgraded(newImplementation);
    }

    function proxiableUUID() external pure override returns (bytes32) {
        return ERC1967Slots.IMPLEMENTATION_SLOT;
    }
}
