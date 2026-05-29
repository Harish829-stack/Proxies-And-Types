import hre from "hardhat";

async function main() {
  const { ethers } = await hre.network.create();
  const [owner] = await ethers.getSigners();
  const proxyAddress = "0xCf7Ed3AccA5a467e9e704C703E8D87F634fB0Fc9"; // TransparentProxy address
  const proxyAdminAddress = "0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0"; // ProxyAdmin address
  const newImpl = "0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512"; // ImplementationV2 address

  const Pxy = await ethers.getContractAt("ImplementationV1", proxyAddress);
  console.log("owner of proxy is : ", await Pxy.owner());

  // In UUPS, the upgrade logic is in the implementation contract itself,
  // protected by the implementation's onlyOwner modifier. 
  // We upgrade by calling upgradeTo directly on the proxy address as the owner EOA.
  const tx = await Pxy.upgradeTo(newImpl);
  await tx.wait();
  console.log("Proxy upgraded to ImplementationV2:", newImpl);

  // Optionally initialize V2
  const proxyAsV2 = await ethers.getContractAt("ImplementationV2", proxyAddress);
  await proxyAsV2.setMessage("this is version 2");

  console.log("ImplementationV2 initialized with message", await proxyAsV2.message());
}

main().catch((e) => { console.error(e); process.exitCode = 1; });
