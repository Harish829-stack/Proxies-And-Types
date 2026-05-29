import hre from "hardhat";

async function main(){
    
    const {ethers}= await hre.network.create();
    const Provider= await ethers.provider;
    const [deployer,user1,user2]= await ethers.getSigners();
    const ImplV2= await ethers.getContractFactory("ImplementationV2");
    console.log("balace of deployer: ",await Provider.getBalance(deployer));
    const implv2= await ImplV2.deploy();
    console.log("implementation deployed at : ", await implv2.getAddress());
}
 main();

 /**
  * localhost 
  * jatinsharma@Akshay-709-M1-C07JY0FDQ6P0 Transparent % npx hardhat run scripts/deployImplementation.ts --network localhost

implementation deployed at :  0xB7f8BC63BbcaD18155201308C8f3540b07f84F5e
  */