import { ethers } from "hardhat";
import { expect } from "chai";
import { Treasury } from "../typechain-types";
import { SignerWithAddress } from "@nomiclabs/hardhat-ethers/signers";

describe("Treasury", function () {
  let treasury: Treasury;
  let owner: SignerWithAddress;

  beforeEach(async () => {
    [owner] = await ethers.getSigners() as SignerWithAddress[];
    const TreasuryFactory = await ethers.getContractFactory("Treasury");
    treasury = await TreasuryFactory.deploy(ethers.utils.parseEther("1000"));
    await treasury.deployed();
  });

  it("Should return correct balances per category", async function () {
    const high = await treasury.getBalance(0);
    const experimental = await treasury.getBalance(1);
    const operational = await treasury.getBalance(2);

    expect(high.toString()).to.equal(ethers.utils.parseEther("600").toString());
    expect(experimental.toString()).to.equal(ethers.utils.parseEther("300").toString());
    expect(operational.toString()).to.equal(ethers.utils.parseEther("100").toString());
  });

  it("Should spend funds and prevent overspending", async function () {
    await treasury.spend(0, ethers.utils.parseEther("100"));
    let high = await treasury.getBalance(0);
    expect(high.toString()).to.equal(ethers.utils.parseEther("500").toString());

    await expect(treasury.spend(0, ethers.utils.parseEther("1000"))).to.be.revertedWith("Insufficient funds");
  });

  it("Should allow spending exactly remaining balance", async function () {
    await treasury.spend(2, ethers.utils.parseEther("100"));
    const balance = await treasury.getBalance(2);
    expect(balance.toNumber()).to.equal(0);
  });
});
