import hre from "hardhat";

async function main() {
    const { ethers } = await hre.network.create();
    const [owner] = await ethers.getSigners();
    const Factory = await ethers.getContractAt("VaultFactory", "0xCf7Ed3AccA5a467e9e704C703E8D87F634fB0Fc9");
    // 1. Simulate the transaction to get the return value (the new vault's address)
    const vaultAddress = await Factory.createVault.staticCall("First Vault");
    
    // 2. Actually execute the transaction on the network
    const tx = await Factory.createVault("First Vault");
    // console.log("valut address is: ", tx.target).   this will not work in this scenerio. so we can use static call or ignition modules for this type of deployment
    await tx.wait();
    
    console.log("Vault deployed to:", vaultAddress);
}

main().catch((e) => { console.error(e); process.exitCode = 1; });


/**
 * Vault deployed to: 0xd8058efe0198ae9dD7D563e1b4938Dcbc86A1F81
 */
/**
 * when we are calling createVault function from the factory, we are not deploying a new contract, 
 * instead we are deploying a new beacon proxy which is pointing to the same beacon.
 * so if we just do tx = await Factory.createVault("First Vault")
 *     await tx.wait()
 * console.log("Vault deployed to:", tx.to);
 * 
 */