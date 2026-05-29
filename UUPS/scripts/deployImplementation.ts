import hre from "hardhat";

async function main() {
  const { ethers } = await hre.network.create()
  const ImplV1 = await ethers.getContractFactory("ImplementationV1");
  const implV1 = await ImplV1.deploy();
  console.log("ImplementationV1 deployed at:", await implV1.getAddress());
}

main().catch((e) => { console.error(e); process.exitCode = 1; });

/**
 * jatinsharma@Akshay-709-M1-C07JY0FDQ6P0 UUPS % npx hardhat run scripts/deployImplementation.ts --network loc
alhost

ImplementationV1 deployed at: 0x5FbDB2315678afecb367f032d93F642f64180aa3
jatinsharma@Akshay-709-M1-C07JY0FDQ6P0 UUPS % 
 */