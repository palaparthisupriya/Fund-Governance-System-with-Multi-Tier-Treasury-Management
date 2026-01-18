import { ethers } from "hardhat";

async function main() {
  const [deployer, ...members] = await ethers.getSigners();
  console.log("Deployer address:", deployer.address);

  const DAOAddress = process.env.DAO_ADDRESS || "";
  const TreasuryAddress = process.env.TREASURY_ADDRESS || "";
  if (!DAOAddress || !TreasuryAddress) throw new Error("Set DAO_ADDRESS and TREASURY_ADDRESS in .env");

  const DAOGovernance = await ethers.getContractFactory("DAOGovernance");
  const dao = DAOGovernance.attach(DAOAddress);

  const Treasury = await ethers.getContractFactory("Treasury");
  const treasury = Treasury.attach(TreasuryAddress);

  console.log("Seeding state...");

  // Deposit ETH for members
  for (let i = 0; i < 5; i++) {
    const stakeAmount = ethers.utils.parseEther((10 * (i + 1)).toString());
    await dao.connect(members[i]).deposit({ value: stakeAmount });
    console.log(`Member ${members[i].address} deposited ${ethers.utils.formatEther(stakeAmount)} ETH`);
  }

  // Create sample proposals
  console.log("Creating sample proposals...");
  const proposal1 = await dao.connect(members[0]).propose(0, members[1].address, ethers.utils.parseEther("5"), "Invest in Project Alpha");
  const p1 = await proposal1.wait();
  const proposalId1 = 1;

  const proposal2 = await dao.connect(members[1]).propose(1, members[2].address, ethers.utils.parseEther("3"), "Test experimental protocol");
  const p2 = await proposal2.wait();
  const proposalId2 = 2;

  const proposal3 = await dao.connect(members[2]).propose(2, members[3].address, ethers.utils.parseEther("1"), "Purchase DAO analytics tool");
  const p3 = await proposal3.wait();
  const proposalId3 = 3;

  console.log("Proposals created.");

  // Cast votes
  console.log("Casting votes...");
  await dao.connect(members[0]).castVote(proposalId1, 1); // For
  await dao.connect(members[1]).castVote(proposalId2, 1);
  await dao.connect(members[2]).castVote(proposalId3, 1);

  // Delegation
  console.log("Delegating votes...");
  await dao.connect(members[3]).delegate(members[0].address);
  await dao.connect(members[4]).delegate(members[1].address);

  console.log("✅ Seed state completed successfully.");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
