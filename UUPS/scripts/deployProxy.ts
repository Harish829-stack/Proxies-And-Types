import hre from "hardhat";

async function main() {
  const { ethers } = await hre.network.create();
  // Fill these in with actual addresses
  const implementation = "0x5FbDB2315678afecb367f032d93F642f64180aa3"; // ImplementationV1 address
  const admin = "0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0"; // ProxyAdmin address
  const [deployer] = await ethers.getSigners();
  console.log("owner of impl i:",await deployer.getAddress())
  const ImplV1 = await ethers.getContractAt("ImplementationV1", implementation);
  const initData = ImplV1.interface.encodeFunctionData("initialize", [
    await deployer.getAddress(),
    "V1"
  ]);
  const Proxy = await ethers.getContractFactory("UUPSProxy");
  const proxy = await Proxy.deploy(implementation, admin, initData);
  console.log("UUPSProxy deployed at:", await proxy.getAddress());
}

main().catch((e) => { console.error(e); process.exitCode = 1; });

/**
 * jatinsharma@Akshay-709-M1-C07JY0FDQ6P0 UUPS % npx hardhat run scripts/deployProxy.ts --network localhost

UUPSProxy deployed at: 0xCf7Ed3AccA5a467e9e704C703E8D87F634fB0Fc9
jatinsharma@Akshay-709-M1-C07JY0FDQ6P0 UUPS % 
 */
