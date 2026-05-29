import hre from "hardhat";

async function main() {
    const { ethers } = await hre.network.create();
    const [owner] = await ethers.getSigners();
    const VaultImplementation = await ethers.getContractFactory("VaultImplementationV2");
    const vaultImplementation = await VaultImplementation.deploy();
    await vaultImplementation.waitForDeployment();
    console.log("VaultImplementationV2 deployed to:", vaultImplementation.target);
}

main().catch((e) => { console.error(e); process.exitCode = 1; });


/**
 * VaultImplementationV2 deployed to: 0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512
 */