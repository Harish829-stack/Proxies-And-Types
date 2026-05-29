**Transparent Proxy — README**

- **Project**: Transparent (educational Transparent proxy + admin + implementations)
- **Purpose**: Demonstrate a hand-rolled Transparent proxy pattern, deployment scripts, and safe upgrade flows for local testing.

**Quick Start**
- **Compile**: `npx hardhat compile`
- **Run a local node**: `npx hardhat node`
- **Deploy proxy**: `npx hardhat run scripts/deployProxy.ts --network localhost`
- **Deploy implementation V1**: `npx hardhat run scripts/deployImplementation.ts --network localhost`
- **Deploy implementation V2**: `npx hardhat run scripts/deployImpleV2.ts --network localhost`
- **Upgrade + initialize**: `npx hardhat run scripts/ChangingImpl.ts --network localhost`

**Repository structure (important files)**
- **contracts/**
	- `Proxy.sol` — `TransparentProxy` (proxy logic, eip-1967 slots)
	- `Implementation.sol` — `ImplementationV1` (initial logic + `initialize`)
	- `ImplementationV2.sol` — `ImplementationV2` (new logic + `initializeV2`)
	- `admin.sol` — `ProxyAdmin` (admin contract that calls upgrade functions)
- **scripts/** — deployment and upgrade helper scripts
- **types/**, **artifacts/** — generated types and compiled artifacts

**How the Transparent proxy works**
- The proxy stores state in its own storage slots and delegates calls to an implementation address saved in the implementation slot.
- Upgrades only replace the implementation address; storage stays in the proxy.
- The proxy has an admin slot; when the admin sends calls to the proxy, the proxy reverts on fallback to avoid conflating admin calls and user calls.

**Initialization & storage details**
- Logic contracts use initializers (not constructors). Initializers must be called through the proxy to populate proxy storage.
- `ImplementationV1.initialize(owner, version)` sets `owner` and `version` inside the proxy storage.
- After upgrading to V2, existing storage values (e.g., `owner`, `version`, balances) remain unchanged, because the proxy maintains storage. New V2 state variables occupy new slots and must be initialized separately.

**Upgrade options in this project**
- `ProxyAdmin.upgrade(proxy, newImplementation)` — change implementation only.
- `ProxyAdmin.upgradeAndCall(proxy, newImplementation, data)` — change implementation and delegatecall `data` to the new implementation through the proxy in one tx.

Important note about `upgradeAndCall` and `onlyOwner`
- If `initializeV2` (or any initializer) uses `onlyOwner` where `owner` is an EOA stored in proxy storage, `upgradeAndCall` will revert because the delegatecall is performed with `msg.sender == ProxyAdmin` (a contract), not the EOA owner.
- Safer patterns:
	- Call `proxyAdmin.upgrade(...)` then call `initializeV2(...)` from the owner EOA through the proxy.
	- Or ensure the initializer does not rely on `msg.sender` being an EOA (but this is riskier).

**Example upgrade flow (recommended for this repo)**
1. Deploy `ImplementationV2` and `ProxyAdmin`.
2. As `ProxyAdmin` owner, run `proxyAdmin.upgrade(PROXY_ADDRESS, NEW_IMPLEMENTATION)`.
3. As the `owner` EOA (value already stored in proxy from V1), call `initializeV2(args)` through the proxy address using `ImplementationV2` ABI.

**Use cases**
- Add new features while preserving storage (balances, owner, configuration).
- Fix logic bugs without migrating user data.
- Local testing and learning of upgrade patterns and pitfalls.

**Advantages**
- Clear separation of admin & user interactions.
- Storage persists across upgrades, avoiding data migration when layout is unchanged.

**Disadvantages & risks**
- Centralized upgrade authority (`ProxyAdmin`) is a trust assumption — secure keys (multisig) recommended.
- Storage layout must remain compatible between versions or data can be corrupted.
- `upgradeAndCall` can silently fail if initializer constraints (like `onlyOwner`) are not designed for the caller.

**Transparent vs UUPS and OpenZeppelin proxies**
- Transparent: `ProxyAdmin` externally calls the proxy to perform upgrades. Proxy is passive.
- UUPS: upgrade logic is inside the implementation (the implementation contract exposes `upgradeTo`). Proxy is minimal. UUPS is gas-efficient but requires secure implementation upgrade functions.
- OpenZeppelin `TransparentUpgradeableProxy`: a well-tested implementation of this pattern; prefer it for production.

**Best practices**
- Keep variable ordering and types unchanged between versions.
- Use initializers for logic contracts and avoid constructors for proxied logic.
- Test upgrade flows on a local node (`npx hardhat node`) before deploying to public networks.
- Use multisig for `ProxyAdmin` ownership in production.

**Troubleshooting**
- `UpgradeFailed()` / revert on `upgradeAndCall`: likely initializer reverted because `msg.sender` was the `ProxyAdmin` contract. Use `upgrade()` then initialize from the owner EOA.
- Scripts not printing logs: ensure they use `const { ethers } = hre;` and include `main().catch(...)`.
- Storage corruption after upgrade: stop and inspect variable ordering and storage slots.

**Further reading**
- EIP-1967: https://eips.ethereum.org/EIPS/eip-1967
- OpenZeppelin Upgrades docs: https://docs.openzeppelin.com/contracts/4.x/api/proxy

---
Update this README with your deployed addresses and any project-specific notes.
