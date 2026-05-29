

import hre from "hardhat";

async function main(){
    
    const {ethers}= await hre.network.create();
    const Admin= await ethers.getContractFactory("ProxyAdmin");
    const admin= await Admin.deploy();
    console.log("admin contract deployed at : ", await admin.getAddress());
}
 main();


 /** local deployment
  * jatinsharma@Akshay-709-M1-C07JY0FDQ6P0 Transparent % npx hardhat run scripts/deployAdmin.ts --network localhost

admin contract deployed at :  0x0165878A594ca255338adfa4d48449f69242Eb8F
jatinsharma@Akshay-709-M1-C07JY0FDQ6P0 Transparent % 
  */