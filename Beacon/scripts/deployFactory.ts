import hre from "hardhat";

async function main() {
    const { ethers } = await hre.network.create();
    const [owner] = await ethers.getSigners();
    const Factory = await ethers.getContractFactory("VaultFactory");
    const factory = await Factory.deploy("0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0");
    await factory.waitForDeployment();
    console.log("Factory deployed to:", factory.target);
}

main().catch((e) => { console.error(e); process.exitCode = 1; });

/**
 * Factory deployed to: 0xCf7Ed3AccA5a467e9e704C703E8D87F634fB0Fc9
 */
