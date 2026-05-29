// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface ITransparentProxy {
    function upgradeTo(address newImplementation) external;

    function upgradeToAndCall(
        address newImplementation,
        bytes calldata data
    ) external payable;

    function changeAdmin(address newAdmin) external;

    function getImplementation() external view returns (address);
}

contract ProxyAdmin {
    address public owner;

    error NotOwner();
    error ZeroAddress();

    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner();
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    function upgrade(
        address proxy,
        address newImplementation
    ) external onlyOwner {
        ITransparentProxy(proxy).upgradeTo(newImplementation);
    }

    function upgradeAndCall(
        address proxy,
        address newImplementation,
        bytes calldata data
    ) external payable onlyOwner {
        ITransparentProxy(proxy).upgradeToAndCall{value: msg.value}(
            newImplementation,
            data
        );
    }

    function changeProxyAdmin(
        address proxy,
        address newAdmin
    ) external onlyOwner {
        if (newAdmin == address(0)) revert ZeroAddress();

        ITransparentProxy(proxy).changeAdmin(newAdmin);
    }

    function transferOwnership(address newOwner) external onlyOwner {
        if (newOwner == address(0)) revert ZeroAddress();

        owner = newOwner;
    }
}

/**
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/proxy/transparent/ProxyAdmin.sol";
 */