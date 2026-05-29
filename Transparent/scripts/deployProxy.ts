

import hre from "hardhat";
async function main(){
    
    const {ethers}= await hre.network.create();
    const [deployer]= await ethers.getSigners();
    const ownerAddress= await deployer.getAddress();
    const ImplV1= await ethers.getContractAt("ImplementationV1","0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0");
    const initData = ImplV1.interface.encodeFunctionData("initialize", [
    ownerAddress,
    "V1"
]);
    const Proxy= await ethers.getContractFactory("TransparentProxy");
    const proxy= await Proxy.deploy("0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0","0x0165878A594ca255338adfa4d48449f69242Eb8F",initData);
    console.log("proxy contract deployed at : ", await proxy.getAddress());
}
 main();

 /**
  * jatinsharma@Akshay-709-M1-C07JY0FDQ6P0 Transparent % npx hardhat run scripts/deployProxy.ts --network localhost

proxy contract deployed at :  0x2279B7A0a67DB372996a5FaB50D91eAA73d2eBe6
jatinsharma@Akshay-709-M1-C07JY0FDQ6P0 Transparent % 
  */