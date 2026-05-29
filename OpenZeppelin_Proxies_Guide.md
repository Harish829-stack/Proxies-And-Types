# OpenZeppelin Proxies: Why We Use Them

When building upgradeable smart contracts, writing the low-level assembly for `delegatecall` and managing raw storage slots (like `EIP-1967` standard slots) is tedious and highly prone to security vulnerabilities. 

**OpenZeppelin (OZ) Abstracts the Complexity Away.** 

By using the `@openzeppelin/contracts-upgradeable` and `@openzeppelin/contracts/proxy` libraries, developers do not have to write proxy mechanics from scratch every time. 

---

## What OpenZeppelin Provides Out of the Box

Instead of manually writing `Impl.sol`, `Proxy.sol`, and `ERC1967Slots`, OpenZeppelin provides:

1. **Fully Audited Proxy Contracts:** OZ gives you `ERC1967Proxy.sol`, `BeaconProxy.sol`, and `UpgradeableBeacon.sol` ready to deploy. You don't write them; you just deploy them.
2. **The `Initializable` pattern:** Prevents your implementation from being initialized multiple times (replacing standard constructors).
3. **Storage Collision Protection:** Through the `UUPSUpgradeable` base contract, OZ automatically manages the `EIP-1967` slots and handles the complex `delegatecall` assembly safely.
4. **Hardhat Upgrades Plugin:** By using `@openzeppelin/hardhat-upgrades`, you don't even have to write complex scripts. The plugin checks for storage layout collisions automatically before you upgrade!

---

## What the Developer Actually Writes (Customization vs Base Setup)

When using OpenZeppelin, the developer's job shifts from "writing proxy architecture" to simply "writing business logic". Here is the separation of concerns:

### 1. The Base Setup (Required Boilerplate)
Every OZ Upgradeable contract requires this minimal base setup:
- Inherit `Initializable`
- A constructor with `_disableInitializers()` to lock the raw implementation contract.
- An `initialize()` function that calls the `__Init()` functions of any parent contracts (e.g., `__Ownable_init()`).

### 2. Developer Customizable Elements (Your Logic)
This is where you actually spend your time. You are completely free to customize:
- **State Variables:** (e.g., `uint256 public balance;`)
- **Business Logic Functions:** (e.g., `deposit()`, `withdraw()`, `createVault()`)
- **Access Control:** You define *who* can call what using modifiers like `onlyOwner`.

### 3. The ONLY Proxy Function You Customize: `_authorizeUpgrade`
If you are using **UUPS**, you don't write the `upgradeTo` function or assembly. Instead, OZ provides the upgrade logic internally and forces you to override a single internal hook: `_authorizeUpgrade(address newImplementation)`.

You customize this hook to define **WHO** has the authority to upgrade the contract.

```solidity
/**
 * @dev This is all the proxy code you write! 
 * By adding `onlyOwner`, you tell OpenZeppelin that only the admin can upgrade.
 * You could customize this further (e.g. `onlyDAO`, or `require(votes > 100)`)
 */
function _authorizeUpgrade(address newImplementation) internal override onlyOwner {}
```

## Summary for Beacon Proxies

For Beacon Proxies, it's even simpler! 
Because the upgrade logic lives inside the `UpgradeableBeacon` contract (which OZ wrote for you), your Implementation contract **doesn't need any proxy logic at all**. You just write standard business logic (with the `Initializable` setup) and deploy!
