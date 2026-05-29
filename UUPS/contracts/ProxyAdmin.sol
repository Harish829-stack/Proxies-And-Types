// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IUpgrade {
    function upgradeTo(address newImplementation) external;
}

contract ProxyAdmin {

    address public owner;

    modifier onlyOwner() {
        require(msg.sender == owner, "not owner");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    function transferOwnership(address newOwner) external onlyOwner {
        owner = newOwner;
    }

    function upgrade(
        address proxy,
        address implementation
    ) external onlyOwner {

        IUpgrade(proxy).upgradeTo(implementation);
    }
}