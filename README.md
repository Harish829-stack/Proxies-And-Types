# Smart Contract Proxies: A Comprehensive Guide

Smart contracts on Ethereum are immutable by default. Once deployed, their code cannot be changed. To fix bugs, add new features, or optimize gas, developers use the **Proxy Pattern**.

This repository explores the three dominant proxy architectures: **Transparent**, **UUPS**, and **Beacon** proxies.

---

## 🛑 Critical Rules for Working with Proxies

Before diving into the types, you must understand two golden rules:

1. **The ABI / Address Rule**: When interacting with a proxy from a script or frontend, you must **always** use the Implementation's ABI, but point it at the Proxy's address. The proxy contract itself has no functions (except a fallback), so you must tell your tools (like Ethers.js) what functions the implementation has.
2. **The Storage Collision Rule**: The Proxy and the Implementation share the exact same storage layout. The implementation's logic executes *inside* the proxy's state (via `delegatecall`). If you are not extremely careful, the implementation's variables can overwrite the proxy's administrative variables, destroying the contract.

### 🏭 Direct Deployment vs. Factory Deployment (`tx.target` issue)
When deploying contracts normally, your transaction directly creates the contract. In Ethers v6, `contract.target` easily gives you the address. 

However, when using a **Factory** to deploy proxies, you send the transaction **TO** the factory (`tx.to == FactoryAddress`). The proxy is created *internally* by the EVM. Ethers does not automatically know this internal address. You must use `.staticCall()` to simulate the return value or parse the emitted events to find your new proxy!

---

## 1. Transparent Proxy Pattern

### The Intuition
The Transparent proxy was created to solve the **"Function Selector Clash"** problem. What happens if both the Proxy and the Implementation have a function named `upgradeTo()`? Which one gets called? 

The Transparent proxy solves this by checking *who* is calling. If the **Admin** calls, the proxy answers and executes admin functions (like upgrading). If **Anyone Else** calls, the proxy blindly forwards (`delegatecall`) the request to the implementation.

### Architecture Diagram
```text
      Admin ────────┐                 User ───────┐
                    ▼                             ▼
           ┌─────────────────┐             ┌───────────────┐
           │Transparent Proxy│             │Implementation │
           ├─────────────────┤             ├───────────────┤
           │ - upgradeTo()   │◄──If Admin  │ - transfer()  │
           │ - admin()       │             │ - getBalance()│
           │ - fallback()    │───If User──►│ - upgradeTo() │ 
           └─────────────────┘             └───────────────┘
```

* **How it's upgraded**: The Admin calls `upgradeTo(newImplementation)` directly on the Proxy.
* **Advantages**: Very safe. Total separation of administrative logic from user logic.
* **Disadvantages**: **High Gas Costs!** Every single transaction forces the EVM to load the admin's address from storage and check if `msg.sender == admin`. This overhead adds up.
* **Real-World Use Case**: Older DeFi protocols (like early dYdX or Synthetix implementations). Often wrapped in a master `ProxyAdmin` contract.

---

## 2. UUPS Proxy (Universal Upgradeable Proxy Standard)

### The Intuition
*"Why put the upgrade logic in the proxy and pay gas to check the admin every time? Let's move the upgrade logic into the Implementation!"*

In UUPS (ERC1822), the proxy is stripped down to be as lightweight as possible. It has no admin checks. It simply forwards *everything* to the implementation. The `upgradeTo()` function actually lives inside the Implementation contract itself!

### Architecture Diagram
```text
                User / Admin
                     │
                     ▼
           ┌─────────────────┐       ┌────────────────────────┐
           │   UUPS Proxy    │       │     Implementation     │
           ├─────────────────┤       ├────────────────────────┤
           │ - fallback()    │──────►│ - transfer()           │
           │                 │       │ - upgradeTo()  ◄───────│ (Admin logic lives here!)
           └─────────────────┘       └────────────────────────┘
```

* **How it's upgraded**: The Admin sends an `upgradeTo()` transaction to the Proxy address, but the logic executes from the Implementation. The implementation updates the Proxy's storage slot to point to the new code.
* **Why it was an upgrade**: It entirely removes the gas-heavy `msg.sender` check from the proxy.
* **Advantages**: Extremely cheap to deploy and highly gas-optimized for end-users.
* **Disadvantages**: **High Risk.** If you deploy a new implementation that *forgets* to include the `upgradeTo()` function, your proxy is permanently bricked and can never be upgraded again!
* **Real-World Use Case**: The modern standard for almost all upgradeable dApps. OpenZeppelin now heavily encourages UUPS over Transparent proxies.

---

## 3. Beacon Proxy Pattern

### The Intuition
*"What if my protocol has 10,000 users, and every user gets their own personal Proxy vault? How do I upgrade 10,000 proxies?"*

Upgrading Transparent or UUPS proxies requires sending an upgrade transaction to *every single proxy*. Doing this 10,000 times would cost millions in gas. 

A Beacon Proxy solves this by not storing the implementation address itself. Instead, it stores the address of a central **Beacon** contract. On every call, the proxy asks the Beacon, "What is the current implementation?" and then routes the call.

### Architecture Diagram
```text
 ┌─────────┐      ┌─────────┐      ┌─────────┐
 │ Proxy 1 │      │ Proxy 2 │      │ Proxy 3 │
 └────┬────┘      └────┬────┘      └────┬────┘
      │                │                │
      └────────────────┼────────────────┘
                       ▼
                 ┌──────────┐  Admin calls upgradeTo() here
                 │  Beacon  │ ◄────────────────────────────
                 └────┬─────┘
                      │
                      ▼
             ┌─────────────────┐
             │ Implementation  │
             └─────────────────┘
```

* **How it's upgraded**: The Admin calls `upgradeTo(newImplementation)` exactly **once** on the central Beacon contract. Instantly, all 10,000 proxies are upgraded because they all ask the Beacon where to route their logic!
* **Why it was an upgrade**: It enables mass-upgradability for factory-based deployments.
* **Advantages**: Upgrading 1 proxy costs the exact same gas as upgrading 1,000,000 proxies.
* **Disadvantages**: Slight gas overhead on every user transaction because the proxy has to do an external call to the Beacon before it can do its `delegatecall`.
* **Real-World Use Case**: Smart Contract Wallets (like Safe or Argent where every user gets a wallet contract), NFT Collections, or Vault Factories (exactly like the `VaultFactory` in this repository!).
