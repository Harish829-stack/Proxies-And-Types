import hre from "hardhat";

async function main() {
  const { ethers } = await hre.network.create();

  const implementation = await ethers.getContractAt("ProxyAdmin", "0x5FbDB2315678afecb367f032d93F642f64180aa3");
  console.log("implementation owner is :",await implementation.owner())
  
}

main().catch((e) => { console.error(e); process.exitCode = 1; });
