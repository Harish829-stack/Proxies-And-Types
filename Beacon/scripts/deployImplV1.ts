import hre from "hardhat";

async function main() {
  const { ethers } = await hre.network.create();
  const [owner] = await ethers.getSigners();
  const VaultImplementation = await ethers.getContractFactory("VaultImplementation");
  const vaultImplementation = await VaultImplementation.deploy();
  await vaultImplementation.waitForDeployment();
  console.log(vaultImplementation);
  console.log("VaultImplementation deployed to:", vaultImplementation.target);
}

main().catch((e) => { console.error(e); process.exitCode = 1; });

/**
 * VaultImplementation deployed to: 0x5FbDB2315678afecb367f032d93F642f64180aa3
 */