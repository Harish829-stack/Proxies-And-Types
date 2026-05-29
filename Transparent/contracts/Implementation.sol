// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

contract ImplementationV1 is ReentrancyGuard {
    address public owner;
    string public version;
    uint256 public totalDeposits;
    mapping(address => uint256) public individualDeposits;
    bool private initialized;

    error AlreadyInitialized();
    error ZeroOwner();
    error InsufficientBalance();
    error TransferFailed();
    error NotOwner();

    event Initialized(address owner, string version);
    event Deposited(address indexed user, uint256 amount);
    event Withdrawn(address indexed user, uint256 amount);

    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner();
        _;
    }

    function initialize(
        address _owner,
        string memory _version
    ) external {
        if (initialized) revert AlreadyInitialized();
        if (_owner == address(0)) revert ZeroOwner();

        initialized = true;

        owner = _owner;
        version = _version;

        emit Initialized(_owner, _version);
    }

    function deposit() external payable {
        individualDeposits[msg.sender] += msg.value;
        totalDeposits += msg.value;

        emit Deposited(msg.sender, msg.value);
    }

    function withdraw(uint256 amount) external {
        if (individualDeposits[msg.sender] < amount) {
            revert InsufficientBalance();
        }

        individualDeposits[msg.sender] -= amount;
        totalDeposits -= amount;

        (bool success, ) = payable(msg.sender).call{value: amount}("");

        if (!success) revert TransferFailed();

        emit Withdrawn(msg.sender, amount);
    }

    function getVersion() external pure returns (string memory) {
        return "V1";
    }
}


/**
 * 
pragma solidity ^0.8.20;

import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";

contract ImplementationV1 is Initializable {
    address public owner;
    string public version;
    uint256 public totalDeposits;
    mapping(address => uint256) public individualDeposits;

    error NotOwner();
    error InsufficientBalance();
    error TransferFailed();

    event Initialized(address owner, string version);
    event Deposited(address indexed user, uint256 amount);
    event Withdrawn(address indexed user, uint256 amount);

    modifier onlyOwner() {
        if (msg.sender != owner) revert NotOwner();
        _;
    }

    function initialize(
        address _owner,
        string memory _version
    ) public initializer {
        require(_owner != address(0), "Zero owner");

        owner = _owner;
        version = _version;

        emit Initialized(_owner, _version);
    }

    function deposit() external payable {
        individualDeposits[msg.sender] += msg.value;
        totalDeposits += msg.value;

        emit Deposited(msg.sender, msg.value);
    }

    function withdraw(uint256 amount) external {
        if (individualDeposits[msg.sender] < amount) {
            revert InsufficientBalance();
        }

        individualDeposits[msg.sender] -= amount;
        totalDeposits -= amount;

        (bool success, ) = payable(msg.sender).call{value: amount}("");

        if (!success) revert TransferFailed();

        emit Withdrawn(msg.sender, amount);
    }

    function getVersion() external pure returns (string memory) {
        return "V1";
    }
}
 */


