import hre from "hardhat";

async function main() {
    const { ethers } = await hre.network.create();
    const [owner,user1,user2] = await ethers.getSigners();
   

    //this is proxy vault with implementation v1


    // const Vault = await ethers.getContractAt("VaultImplementation", "0xd8058efe0198ae9dD7D563e1b4938Dcbc86A1F81");
    // const tx = await Vault.connect(user2).deposit({ value: ethers.parseEther("1000") });
    // await tx.wait();
    // const balance1= ethers.formatEther( await Vault.getBalance(user2))
    // console.log("Vault balance is: ", balance1);

    // const tx1 = await Vault.connect(user2).withdraw(ethers.parseEther("500"));
    // await tx1.wait();
    // const balance2= ethers.formatEther( await Vault.getBalance(user1))
    // console.log("Vault balance is: ", balance2);

    // console.log("version is : ",await Vault.getVersion());




    //changing implementation



    // const beacon = await ethers.getContractAt("Beacon", "0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0");
    // const tx = await beacon.upgradeTo("0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512");
    // await tx.wait();
    // console.log("Implementation changed successfully");






    //now interacting with same proxy vault with updated implementaiton



     const Vault = await ethers.getContractAt("VaultImplementationV2", "0xd8058efe0198ae9dD7D563e1b4938Dcbc86A1F81");
    const tx = await Vault.connect(user2).deposit({ value: ethers.parseEther("1000") });
    await tx.wait();
    const balance1= ethers.formatEther( await Vault.getBalance(user2))
    console.log("Vault balance is: ", balance1);

    const tx1 = await Vault.connect(user2).withdraw(ethers.parseEther("500"));
    await tx1.wait();
    const balance2= ethers.formatEther( await Vault.getBalance(user1))
    console.log("Vault balance is: ", balance2);

    console.log("version is : ",await Vault.getVersion2());




}
main().catch((e) => { console.error(e); process.exitCode = 1; });




/**
 * Interaction result->
 * 
 * jatinsharma@Akshay-709-M1-C07JY0FDQ6P0 Beacon % npx hardhat run ./scripts/InteractUserVault.ts --network localhost

Vault balance is:  1500.0
Vault balance is:  1499.9999999999999995
version is :  V1
jatinsharma@Akshay-709-M1-C07JY0FDQ6P0 Beacon % npx hardhat run ./scripts/InteractUserVault.ts --network localhost

Implementation changed successfully
jatinsharma@Akshay-709-M1-C07JY0FDQ6P0 Beacon % npx hardhat run ./scripts/InteractUserVault.ts --network localhost

Vault balance is:  2000.0
Vault balance is:  1499.9999999999999995
version is :  V2
 * 
 * 
 * 
 */


