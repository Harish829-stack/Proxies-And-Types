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

contract UUPSProxy {

    constructor(
        address implementation,
        address admin,
        bytes memory initData
    ) payable {

        require(implementation.code.length > 0, "invalid implementation");

        ERC1967Slots.setImplementation(implementation);
        ERC1967Slots.setAdmin(admin);

        if (initData.length > 0) {
            (bool success, ) = implementation.delegatecall(initData);
            require(success, "initialization failed");
        }
    }

    fallback() external payable {
        _delegate();
    }

    receive() external payable {
        _delegate();
    }

    function _delegate() internal {

        address implementation = ERC1967Slots.getImplementation();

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
}