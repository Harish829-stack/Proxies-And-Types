// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract TransparentProxy {
    bytes32 private constant IMPLEMENTATION_SLOT =
        bytes32(uint256(keccak256("eip1967.proxy.implementation")) - 1);

    bytes32 private constant ADMIN_SLOT =
        bytes32(uint256(keccak256("eip1967.proxy.admin")) - 1);

    error NotAdmin();
    error ZeroAddress();
    error AdminCannotFallback();
    error InitializationFailed();
    error UpgradeFailed();

    event Upgraded(address indexed implementation);
    event AdminChanged(address indexed oldAdmin, address indexed newAdmin);

    constructor(
        address _implementation,
        address _admin,
        bytes memory _initData
    ) payable {
        if (_implementation == address(0)) revert ZeroAddress();
        if (_admin == address(0)) revert ZeroAddress();

        _setImplementation(_implementation);
        _setAdmin(_admin);

        if (_initData.length > 0) {
            (bool ok, ) = _implementation.delegatecall(_initData);

            if (!ok) revert InitializationFailed();
        }
    }

    modifier onlyAdmin() {
        if (msg.sender != _getAdmin()) revert NotAdmin();
        _;
    }

    function upgradeTo(address newImplementation) external onlyAdmin {
        if (newImplementation == address(0)) revert ZeroAddress();

        _setImplementation(newImplementation);

        emit Upgraded(newImplementation);
    }

    function upgradeToAndCall(
        address newImplementation,
        bytes calldata data
    ) external payable onlyAdmin {
        if (newImplementation == address(0)) revert ZeroAddress();

        _setImplementation(newImplementation);

        emit Upgraded(newImplementation);

        if (data.length > 0) {
            (bool ok, ) = newImplementation.delegatecall(data);

            if (!ok) revert UpgradeFailed();
        }
    }

    function changeAdmin(address newAdmin) external onlyAdmin {
        if (newAdmin == address(0)) revert ZeroAddress();

        address oldAdmin = _getAdmin();

        _setAdmin(newAdmin);

        emit AdminChanged(oldAdmin, newAdmin);
    }

    function getImplementation() external view onlyAdmin returns (address) {
        return _getImplementation();
    }

    function getAdmin() external view onlyAdmin returns (address) {
        return _getAdmin();
    }

    fallback() external payable {
        if (msg.sender == _getAdmin()) {
            revert AdminCannotFallback();
        }

        _delegate(_getImplementation());
    }

    receive() external payable {
        _delegate(_getImplementation());
    }

    function _delegate(address implementation) internal {
        assembly {
            calldatacopy(0, 0, calldatasize())

            let result := delegatecall(
                gas(),
                implementation,
                0,
                calldatasize(),
                0,
                0
            )

            returndatacopy(0, 0, returndatasize())

            switch result
            case 0 {
                revert(0, returndatasize())
            }
            default {
                return(0, returndatasize())
            }
        }
    }

    function _setImplementation(address implementation) internal {
        bytes32 slot = IMPLEMENTATION_SLOT;

        assembly {
            sstore(slot, implementation)
        }
    }

    function _setAdmin(address admin) internal {
        bytes32 slot = ADMIN_SLOT;

        assembly {
            sstore(slot, admin)
        }
    }

    function _getImplementation()
        internal
        view
        returns (address implementation)
    {
        bytes32 slot = IMPLEMENTATION_SLOT;

        assembly {
            implementation := sload(slot)
        }
    }

    function _getAdmin() internal view returns (address admin) {
        bytes32 slot = ADMIN_SLOT;

        assembly {
            admin := sload(slot)
        }
    }
}

/**
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/proxy/transparent/TransparentUpgradeableProxy.sol";
 */