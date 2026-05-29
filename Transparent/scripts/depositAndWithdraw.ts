import hre from "hardhat";
import { ImplementationV1__factory } from "../types/ethers-contracts/index.js";
const {ethers}= await hre.network.create();
async function main(){
    const [,user1,user2,user3]= await ethers.getSigners();
    const Vault= await ethers.getContractAt("ImplementationV2","0x2279B7A0a67DB372996a5FaB50D91eAA73d2eBe6");


               // //  testing deposit

    await Vault.connect(user1).deposit({value:ethers.parseEther("100")});
    const currBal1= await Vault.individualDeposits(user1);
    console.log("current balce is : ",await ethers.formatEther(currBal1));

    
                ////testing withdrawel
    const toWithdraw= await ethers.parseEther("10");
    await Vault.connect(user1).withdraw(toWithdraw);
    const currBal= await Vault.individualDeposits(user1);
    console.log("current balce is : ",ethers.formatEther(currBal));


                   ////testing version
    console.log("current version is :", await Vault.connect(user1).getVersion());




}
main();


/**
 * jatinsharma@Akshay-709-M1-C07JY0FDQ6P0 Transparent % npx hardhat run scripts/depositAndWithdraw.ts --network localhost

current balce is :  100.0
current balce is :  90.0
current version is : V2
jatinsharma@Akshay-709-M1-C07JY0FDQ6P0 Transparent % npx hardhat run scripts/depositAndWithdraw.ts --network localhost

current balce is :  190.0
current balce is :  180.0
current version is : V2
jatinsharma@Akshay-709-M1-C07JY0FDQ6P0 Transparent % npx hardhat run scripts/depositAndWithdraw.ts --network localhost

current balce is :  280.0
current balce is :  270.0
current version is : V2
jatinsharma@Akshay-709-M1-C07JY0FDQ6P0 Transparent % npx hardhat run scripts/depositAndWithdraw.ts --network localhost

current balce is :  370.0
current balce is :  360.0
current version is : V2
jatinsharma@Akshay-709-M1-C07JY0FDQ6P0 Transparent % 
 * 
 * 
 * 
 */