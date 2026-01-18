import { ethers } from "hardhat";

async function main() {
    const [deployer] = await ethers.getSigners();

    // Deploy DAO first with a temporary treasury address
    const DAO = await ethers.getContractFactory("DAOGovernance");
    const dao = await DAO.deploy(ethers.constants.AddressZero);
    await dao.deployed();
    console.log("DAO deployed:", dao.address);

    // Deploy Treasury with DAO as governance
    const Treasury = await ethers.getContractFactory("Treasury");
    const treasury = await Treasury.deploy(ethers.utils.parseEther("100"), dao.address);
    await treasury.deployed();
    console.log("Treasury deployed:", treasury.address);

    // If DAO needs treasury address, set it
    await dao.setTreasury(treasury.address);

    // Assign roles
    await dao.grantProposerRole(deployer.address);
    await dao.grantExecutorRole(deployer.address);
    await dao.grantGuardianRole(deployer.address);

    // Optional: seed some state for testing
    await dao.deposit({ value: ethers.utils.parseEther("10") });
    const proposalId = await dao.propose(0, deployer.address, ethers.utils.parseEther("5"), "Initial proposal");
    console.log("Initial proposal created:", proposalId);
}

main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
});
