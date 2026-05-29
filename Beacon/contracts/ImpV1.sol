// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

// Same rules as before:
// - No constructor for state
// - initialize() instead
// - Never change storage order

contract VaultImplementation {

    // ─── Storage Layout ───────────────────────────────────────
    address public owner;           // slot 0
    uint256 public totalDeposits;   // slot 1
    mapping(address => uint256) public balances; // slot 2
    bool private initialized;       // slot 3
    string public vaultName;        // slot 4

    // ─── Errors ───────────────────────────────────────────────
    error AlreadyInitialized();
    error ZeroAddress();
    error NotOwner();
    error InsufficientBalance();
    error TransferFailed();

    // ─── Events ───────────────────────────────────────────────
    event Initialized(address owner, string name);
    event Deposited(address indexed user, uint256 amount);
    event Withdrawn(address indexed user, uint256 amount);

    // Each proxy calls this with its OWN owner and name.
    // ProxyA → initialize(alice, "Alice's Vault")
    // ProxyB → initialize(bob,   "Bob's Vault")
    // Each proxy gets independent state.
    function initialize(
        address _owner,
        string memory _name
    ) external {
        if (initialized) revert AlreadyInitialized();
        if (_owner == address(0)) revert ZeroAddress();
        initialized = true;
        owner = _owner;
        vaultName = _name;
        emit Initialized(_owner, _name);
    }

    function deposit() external payable {
        balances[msg.sender] += msg.value;
        totalDeposits += msg.value;
        emit Deposited(msg.sender, msg.value);
    }

    function withdraw(uint256 amount) external {
        if (balances[msg.sender] < amount) revert InsufficientBalance();
        balances[msg.sender] -= amount;
        totalDeposits -= amount;
        (bool ok, ) = payable(msg.sender).call{value: amount}("");
        if (!ok) revert TransferFailed();
        emit Withdrawn(msg.sender, amount);
    }

    function getBalance(address user) external view returns (uint256) {
        return balances[user];
    }

    function getVersion() external pure returns (string memory) {
        return "V1";
    }
}