// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

contract ImplementationV2 is ReentrancyGuard {
    address public owner;
    string public version;
    uint256 public totalDeposits;
    mapping(address => uint256) public individualDeposits;
    bool private initialized;

    uint256 public withdrawalFee;
    bool public paused;

    error NotOwner();
    error AlreadyInitialized();
    error Paused();
    error InsufficientBalance();
    error TransferFailed();

    event V2Initialized(uint256 fee);
    event PausedState(bool status);

    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner();
        _;
    }

    modifier whenNotPaused() {
        if (paused) revert Paused();
        _;
    }

    function initializeV2(uint256 _fee,string memory newVersion) external {
        if (withdrawalFee != 0) revert AlreadyInitialized();

        withdrawalFee = _fee;
        version= newVersion;

        emit V2Initialized(_fee);
    }

    function deposit() external payable whenNotPaused {
        individualDeposits[msg.sender] += msg.value;
        totalDeposits += msg.value;
    }

    function withdraw(uint256 amount) external nonReentrant whenNotPaused {
        if (individualDeposits[msg.sender] < amount) {
            revert InsufficientBalance();
        }

        uint256 fee = (amount * withdrawalFee) / 10000;
        uint256 payout = amount - fee;

        individualDeposits[msg.sender] -= amount;
        totalDeposits -= amount;

        (bool success, ) = payable(msg.sender).call{value: payout}("");

        if (!success) revert TransferFailed();
    }

    function pause() external onlyOwner {
        paused = true;

        emit PausedState(true);
    }

    function unpause() external onlyOwner {
        paused = false;

        emit PausedState(false);
    }

    function getVersion() external pure returns (string memory) {
        return "V2";
    }
}


/**
pragma solidity ^0.8.20;

import "./ImplementationV1.sol";

contract ImplementationV2 is ImplementationV1 {
    uint256 public withdrawalFee;
    bool public paused;

    error Paused();
    error AlreadyInitialized();

    event V2Initialized(uint256 fee);
    event PauseStateChanged(bool paused);

    modifier whenNotPaused() {
        if (paused) revert Paused();
        _;
    }

    function initializeV2(uint256 _fee) public {
        if (withdrawalFee != 0) revert AlreadyInitialized();

        withdrawalFee = _fee;

        emit V2Initialized(_fee);
    }

    function deposit() external payable whenNotPaused {
        individualDeposits[msg.sender] += msg.value;
        totalDeposits += msg.value;

        emit Deposited(msg.sender, msg.value);
    }

    function withdraw(uint256 amount) external whenNotPaused {
        if (individualDeposits[msg.sender] < amount) {
            revert InsufficientBalance();
        }

        uint256 fee = (amount * withdrawalFee) / 10000;
        uint256 payout = amount - fee;

        individualDeposits[msg.sender] -= amount;
        totalDeposits -= amount;

        (bool success, ) = payable(msg.sender).call{value: payout}("");

        if (!success) revert TransferFailed();

        emit Withdrawn(msg.sender, payout);
    }

    function pause() external onlyOwner {
        paused = true;

        emit PauseStateChanged(true);
    }

    function unpause() external onlyOwner {
        paused = false;

        emit PauseStateChanged(false);
    }

    function getVersion() external pure returns (string memory) {
        return "V2";
    }
}
 */