import { ethers } from "hardhat";
import { expect } from "chai";
import { Timelock } from "../typechain-types";
import { SignerWithAddress } from "@nomiclabs/hardhat-ethers/signers";

describe("Timelock", function () {
  let timelock: Timelock;
  let executor: SignerWithAddress;
  let guardian: SignerWithAddress;

  beforeEach(async () => {
    [executor, guardian] = await ethers.getSigners() as SignerWithAddress[];

    const TimelockFactory = await ethers.getContractFactory("Timelock");
    timelock = await TimelockFactory.deploy();
    await timelock.deployed();

    await timelock.grantExecutorRole(executor.address);
    await timelock.grantGuardianRole(guardian.address);
  });

  it("Should queue proposal and enforce timelock", async function () {
    const now = (await ethers.provider.getBlock("latest")).timestamp;
    await expect(timelock.connect(executor).queue(1, 10))
      .to.emit(timelock, "ProposalQueued")
      .withArgs(1, (await ethers.provider.getBlock("latest")).timestamp + 10);

    // Attempt execute before ETA
    await expect(timelock.connect(executor).execute(1)).to.be.revertedWith("Timelock not expired");

    // Fast-forward time and execute
    await ethers.provider.send("evm_increaseTime", [11]);
    await ethers.provider.send("evm_mine", []);
    await expect(timelock.connect(executor).execute(1))
      .to.emit(timelock, "ProposalExecuted")
      .withArgs(1);
  });

  it("Should allow guardian to cancel", async function () {
    await timelock.connect(executor).queue(2, 10);
    await expect(timelock.connect(guardian).cancel(2))
      .to.emit(timelock, "ProposalCanceled")
      .withArgs(2);

    const eta = await timelock.eta(2);
    expect(eta.toNumber()).to.equal(0);
  });

  it("Should revert cancel if not queued", async function () {
    await expect(timelock.connect(guardian).cancel(3)).to.be.revertedWith("Not queued");
  });
});
