import hre from "hardhat";

async function main() {
  const { ethers } = await hre.network.create();
  const Admin = await ethers.getContractFactory("ProxyAdmin");
  const admin = await Admin.deploy();
  console.log("ProxyAdmin deployed at:", await admin.getAddress());
}

main().catch((e) => { console.error(e); process.exitCode = 1; });
/**
 * jatinsharma@Akshay-709-M1-C07JY0FDQ6P0 UUPS % npx hardhat run scripts/deployAdmin.ts --network localhost

ProxyAdmin deployed at: 0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0
jatinsharma@Akshay-709-M1-C07JY0FDQ6P0 UUPS % 
 */
