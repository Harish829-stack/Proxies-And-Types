import hre from "hardhat";

async function main() {
  const { ethers } = await hre.network.create();
  const ImplV2 = await ethers.getContractFactory("ImplementationV2");
  const implV2 = await ImplV2.deploy();
  console.log("ImplementationV2 deployed at:", await implV2.getAddress());
}

main().catch((e) => { console.error(e); process.exitCode = 1; });
/**
 * jatinsharma@Akshay-709-M1-C07JY0FDQ6P0 UUPS % npx hardhat run scripts/deployImpleV2.ts --network localhost

ImplementationV2 deployed at: 0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512
jatinsharma@Akshay-709-M1-C07JY0FDQ6P0 UUPS % 
 */
