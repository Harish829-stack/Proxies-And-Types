// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./Impl.sol";

contract ImplementationV2 is ImplementationV1 {

    string public message;

    function setMessage(string memory newMessage) external {
        message = newMessage;
    }
}