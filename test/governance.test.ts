import { ethers } from "hardhat";
import { expect } from "chai";
import { DAOGovernance, Treasury } from "../typechain-types";
import { SignerWithAddress } from "@nomiclabs/hardhat-ethers/signers";

describe("DAO Governance", function () {
  let dao: DAOGovernance;
  let treasury: Treasury;
  let deployer: SignerWithAddress, member1: SignerWithAddress, member2: SignerWithAddress;

  beforeEach(async () => {
    [deployer, member1, member2] = await ethers.getSigners() as SignerWithAddress[];

    const TreasuryFactory = await ethers.getContractFactory("Treasury");
    treasury = await TreasuryFactory.deploy(ethers.utils.parseEther("1000"));
    await treasury.deployed();

    const DAOFactory = await ethers.getContractFactory("DAOGovernance");
    dao = await DAOFactory.deploy(treasury.address);
    await dao.deployed();

    await dao.connect(member1).deposit({ value: ethers.utils.parseEther("10") });
    await dao.connect(member2).deposit({ value: ethers.utils.parseEther("20") });
  });

  it("Should allow a member with enough stake to create proposal", async function () {
    const tx = await dao.connect(member1).propose(
      0, // ProposalType.HighConviction
      member2.address,
      ethers.utils.parseEther("1"),
      "Invest in project X"
    );
    const receipt = await tx.wait();
    const event = receipt.events?.find(e => e.event === "ProposalCreated");
    const proposalId = event?.args?.proposalId;

    const proposal = await dao.proposals(proposalId);
    expect(proposal.proposer).to.equal(member1.address);
    expect(proposal.amount.toString()).to.equal(ethers.utils.parseEther("1").toString());
  });

  it("Should revert proposal creation if stake too low", async function () {
    await expect(
      dao.connect(deployer).propose(
        0,
        member2.address,
        ethers.utils.parseEther("1"),
        "Invalid proposal"
      )
    ).to.be.revertedWith("Insufficient stake");
  });
});
