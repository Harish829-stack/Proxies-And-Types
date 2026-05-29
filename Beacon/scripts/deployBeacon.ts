import hre from "hardhat";

async function main() {
    const { ethers } = await hre.network.create();
    const [owner] = await ethers.getSigners();
    const Beacon = await ethers.getContractFactory("Beacon");
    const beacon = await Beacon.deploy("0x5FbDB2315678afecb367f032d93F642f64180aa3");
    await beacon.waitForDeployment();
    console.log("Beacon deployed to:", beacon.target);
}

main().catch((e) => { console.error(e); process.exitCode = 1; });

/**
 * Beacon deployed to: 0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0
 */