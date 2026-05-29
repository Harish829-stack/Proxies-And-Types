// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IBeacon {
    function implementation() external view returns (address);
}

contract BeaconProxy {

    // ─── EIP-1967 Beacon Slot ─────────────────────────────────
    // Note: stores BEACON address, not implementation address directly
    bytes32 private constant BEACON_SLOT =
        bytes32(uint256(keccak256("eip1967.proxy.beacon")) - 1);
    // = 0xa3f0ad74e5423aebfd80d3ef4346578335a9a72aeaee59ff6cb3582b35133d50

    // ─── Constructor ──────────────────────────────────────────
    constructor(address _beacon, bytes memory _initData) {
        require(_beacon != address(0), "Zero address");
        require(_beacon.code.length > 0, "Not a contract");

        _setBeacon(_beacon);

        // Run initialize() via delegatecall
        // Each proxy calls this with its own unique args
        if (_initData.length > 0) {
            address impl = IBeacon(_beacon).implementation();
            (bool ok, ) = impl.delegatecall(_initData);
            require(ok, "Initialization failed");
        }
    }

    // ─── Fallback — asks beacon for implementation each time ──
    fallback() external payable {
        // Step 1: get beacon address from slot
        address beacon = _getBeacon();

        // Step 2: ask beacon for current implementation
        // This is a STATICCALL to beacon.implementation()
        address impl = IBeacon(beacon).implementation();

        // Step 3: delegatecall to implementation
        _delegate(impl);
    }

    receive() external payable {
        address impl = IBeacon(_getBeacon()).implementation();
        _delegate(impl);
    }

    // ─── Delegatecall Assembly ────────────────────────────────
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
            case 0  { revert(0, returndatasize()) }
            default { return(0, returndatasize()) }
        }
    }

    // ─── Beacon Slot Helpers ──────────────────────────────────
    function _getBeacon() internal view returns (address beacon) {
        bytes32 slot = BEACON_SLOT;
        assembly { beacon := sload(slot) }
    }

    function _setBeacon(address beacon) internal {
        bytes32 slot = BEACON_SLOT;
        assembly { sstore(slot, beacon) }
    }
}