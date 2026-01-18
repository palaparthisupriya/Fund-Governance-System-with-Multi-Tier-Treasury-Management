import { ethers } from "hardhat";
import { expect } from "chai";
import { DAOGovernance, Treasury } from "../typechain-types";
import { SignerWithAddress } from "@nomiclabs/hardhat-ethers/signers";

describe("DAO Voting", function () {
  let dao: DAOGovernance;
  let treasury: Treasury;
  let member1: SignerWithAddress, member2: SignerWithAddress, member3: SignerWithAddress;

  let proposalId: number;

  beforeEach(async () => {
    [member1, member2, member3] = await ethers.getSigners() as SignerWithAddress[];

    treasury = await (await ethers.getContractFactory("Treasury")).deploy(ethers.utils.parseEther("1000")) as Treasury;
    await treasury.deployed();

    dao = await (await ethers.getContractFactory("DAOGovernance")).deploy(treasury.address) as DAOGovernance;
    await dao.deployed();

    await dao.connect(member1).deposit({ value: ethers.utils.parseEther("10") });
    await dao.connect(member2).deposit({ value: ethers.utils.parseEther("20") });
    await dao.connect(member3).deposit({ value: ethers.utils.parseEther("30") });

    const tx = await dao.connect(member1).propose(
      0,
      member2.address,
      ethers.utils.parseEther("5"),
      "Test proposal"
    );
    await tx.wait();
    proposalId = 1;
  });

  it("Members can vote", async function () {
    await dao.connect(member1).castVote(proposalId, 1);
    await dao.connect(member2).castVote(proposalId, 0);

    const proposal = await dao.proposals(proposalId);
    expect(proposal.forVotes.toNumber()).to.be.greaterThan(0);
    expect(proposal.againstVotes.toNumber()).to.be.greaterThan(0);
  });

  it("Prevents double voting", async function () {
    await dao.connect(member1).castVote(proposalId, 1);
    await expect(dao.connect(member1).castVote(proposalId, 0)).to.be.revertedWith("Already voted");
  });

  it("Delegation increases voting power", async function () {
    const initialPower = await dao.getVotingPower(member3.address);
    await dao.connect(member1).delegate(member3.address);
    const newPower = await dao.getVotingPower(member3.address);
    expect(newPower.toNumber()).to.be.greaterThan(initialPower.toNumber());
  });

  it("Cannot self-delegate", async function () {
    await expect(dao.connect(member1).delegate(member1.address)).to.be.revertedWith("Cannot self-delegate");
  });
});
