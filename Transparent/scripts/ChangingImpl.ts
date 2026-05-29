

import hre from "hardhat";

async function main() {
  const { ethers } = await hre.network.create()
  
  // Proxy and ProxyAdmin addresses
  const PROXY_ADDRESS = "0x2279B7A0a67DB372996a5FaB50D91eAA73d2eBe6";
  const PROXY_ADMIN_ADDRESS = "0x0165878A594ca255338adfa4d48449f69242Eb8F";
  const NEW_IMPLEMENTATION = "0xB7f8BC63BbcaD18155201308C8f3540b07f84F5e";
  const WITHDRAWAL_FEE = "1"; // 1 wei or your desired fee

  const [deployer] = await ethers.getSigners();
  console.log("upgrading from:", await deployer.getAddress());

  // Get ImplementationV2 ABI to encode the initialization call
  const implV2 = await ethers.getContractAt("ImplementationV2", NEW_IMPLEMENTATION);
  const initData = implV2.interface.encodeFunctionData("initializeV2", [WITHDRAWAL_FEE,"V2"]);

  // Get ProxyAdmin contract
  const proxyAdmin = await ethers.getContractAt("ProxyAdmin", PROXY_ADMIN_ADDRESS);

  // Call upgradeAndCall to upgrade AND initialize in one transaction
  const tx = await proxyAdmin.upgradeAndCall(PROXY_ADDRESS, NEW_IMPLEMENTATION, initData);
  console.log("upgradeAndCall tx hash:", tx.hash);
  
  await tx.wait();
  console.log("proxy upgraded and ImplementationV2 initialized at:", NEW_IMPLEMENTATION);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});

 /**
jatinsharma@Akshay-709-M1-C07JY0FDQ6P0 Transparent % npx hardhat run scripts/ChangingImpl.ts --network localhost

upgrading from: 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266
upgradeAndCall tx hash: 0x8ef3dd2f2cdf071d5c1d28028a154d266868b7d13647ed989765985809bd491d
proxy upgraded and ImplementationV2 initialized at: 0xB7f8BC63BbcaD18155201308C8f3540b07f84F5e
jatinsharma@Akshay-709-M1-C07JY0FDQ6P0 Transparent % 
  */