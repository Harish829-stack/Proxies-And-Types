import hre from "hardhat";

async function main() {
  const { ethers } = await hre.network.create();
  const proxyAddress = "0xCf7Ed3AccA5a467e9e704C703E8D87F634fB0Fc9"; // TransparentProxy address
  const [deployer, user1, user2] = await ethers.getSigners();
  const proxyAsV1 = await ethers.getContractAt("ImplementationV1", proxyAddress);
  const proxyAsV2 = await ethers.getContractAt("ImplementationV2", proxyAddress);

  // User1 deposits
  await proxyAsV1.connect(user1).setValue(10);
  

  // User2 deposits
  await proxyAsV1.connect(user2).setValue(50);
 
 

  const value=await proxyAsV1.connect(user1).value();
  console.log("value is :",value);

  // await proxyAsV2.connect(user1).setMessage("nothing."); //will not happen now
  console.log("message set by proxy is: ", await proxyAsV2.message());

}

main().catch((e) => { console.error(e); process.exitCode = 1; });
