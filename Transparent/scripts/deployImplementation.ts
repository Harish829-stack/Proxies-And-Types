import hre from "hardhat";

async function main(){
    
    const {ethers}= await hre.network.create();
    const Provider= await ethers.provider;
    const [deployer,user1,user2]= await ethers.getSigners();
    const ImplV1= await ethers.getContractFactory("ImplementationV1");
console.log("balace of deployer: ",await Provider.getBalance(deployer));
    const implv1= await ImplV1.deploy();
    console.log("implementation deployed at : ", await implv1.getAddress());
}
 main();

 /**
  * localhost 
  * jatinsharma@Akshay-709-M1-C07JY0FDQ6P0 Transparent % npx hardhat run scripts/deployImplementation.ts --network localhost

implementation deployed at :  0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0
  */