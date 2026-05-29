# Getting the Address of a Factory-Deployed Contract in Ethers v6

When you use a Factory contract to deploy another contract (like a Proxy or Vault), a common point of confusion is how to get the address of the newly created contract. Here is a summary of the issue you faced and the two best ways to solve it.

## 1. The Core Issue: Why `tx.to` doesn't work

In your script, you were calling a state-mutating function on your Factory:
```typescript
const tx = await Factory.createVault("First Vault");
```

### What `tx` actually is:
When you execute `createVault`, Ethers.js does **not** return the result of the Solidity function. Instead, it sends the transaction to the network and immediately returns a `ContractTransactionResponse` object. This object just contains the metadata of the transaction itself (like the transaction hash, gas limit, and the address it was sent to).

### Why `tx.to` gives you the wrong address:
`tx.to` simply tells you the destination of your transaction. Because you called `Factory.createVault(...)`, your transaction was sent **TO the Factory contract**. Therefore, `tx.to` will always equal the Factory's address, not the newly created Vault proxy!

Because the Ethereum Virtual Machine (EVM) processes transactions asynchronously, the only way to get the address of a contract created *inside* a transaction is to either parse the emitted events from the mined receipt, simulate the transaction beforehand, or use a deployment manager.

---

## 2. Solution A: The `staticCall` Method (Code-Based)

In Ethers.js v6, `.staticCall()` is a powerful feature that allows you to execute a state-mutating function locally **as if it were a view function**. 

It tells Ethers: *"Simulate this transaction on the node without spending any gas or permanently changing the blockchain, and tell me exactly what the Solidity function `return` statement gives back."*

```typescript
// 1. Simulate the transaction first.
// The EVM runs it locally and returns the new Vault's address!
const vaultAddress = await Factory.createVault.staticCall("First Vault");

// 2. Now, actually execute the real transaction on the live network.
const tx = await Factory.createVault("First Vault");
await tx.wait(); // Wait for it to be mined

console.log("Vault deployed to:", vaultAddress);
```

> [!TIP]
> **When to use this:** Use `staticCall` when you are writing custom TypeScript deployment scripts or tests and need the dynamically created address immediately to use in the next line of your script.

---

## 3. Solution B: The Hardhat Ignition Method (Declarative)

Hardhat v3 introduced **Hardhat Ignition**, a declarative deployment system. Instead of writing imperative scripts where you manually manage transactions, await receipts, and extract addresses, you write a "Module" that simply declares *what* you want to happen.

Ignition handles sending the transaction, waiting for block confirmations, parsing the results, and saving the output permanently.

```typescript
// ignition/modules/Vault.ts
import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";

export default buildModule("VaultModule", (m) => {
  // 1. Connect to the already deployed Factory
  const factory = m.contractAt("VaultFactory", "0xDc64a140Aa3E981100a9becA4E685f962f0cF6C9");

  // 2. Tell Ignition to call createVault. 
  // Ignition automatically figures out the return value and tracks it.
  const vault = m.call(factory, "createVault", ["First Vault"]);

  // 3. Return the result so Ignition saves it to a deployments JSON file
  return { vault };
});
```

To run it, you would execute:
`npx hardhat ignition deploy ./ignition/modules/Vault.ts --network localhost`

> [!TIP]
> **When to use this:** Use Hardhat Ignition when deploying to live testnets or mainnet. It automatically manages deployment state, retries failed transactions, and generates a handy `deployments/` folder full of JSON files that your Front-End application can instantly read to find the correct contract addresses.
