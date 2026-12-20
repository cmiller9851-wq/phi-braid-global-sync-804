const {expect}=require("chai"); const {ethers}=require("hardhat");
describe("EscrowWith804",function(){
 it("requires exact proof, pays only immutable beneficiary explicit amount once",async function(){
  const [owner,multisig,beneficiary,attacker]=await ethers.getSigners();
  const proof=ethers.keccak256(ethers.toUtf8Bytes("arweave-tx"));
  const C=await ethers.getContractFactory("EscrowWith804");
  const c=await C.deploy(owner.address,multisig.address,beneficiary.address,proof);
  await owner.sendTransaction({to:await c.getAddress(),value:ethers.parseEther("2")});
  await expect(c.release(ethers.parseEther("1"))).to.be.revertedWith("PHI-BRAID #804 not satisfied");
  await expect(c.connect(multisig).setSync804(true,ethers.ZeroHash)).to.be.revertedWith("proof mismatch");
  await expect(c.connect(attacker).setSync804(true,proof)).to.be.revertedWith("multisig only");
  await c.connect(multisig).setSync804(true,proof);
  await expect(c.connect(attacker).release(ethers.parseEther("1"))).to.be.revertedWith("owner only");
  const before=await ethers.provider.getBalance(beneficiary.address);
  await c.release(ethers.parseEther("1"));
  expect(await ethers.provider.getBalance(beneficiary.address)-before).to.equal(ethers.parseEther("1"));
  await expect(c.release(1)).to.be.revertedWith("PHI-BRAID #804 not satisfied");
 });
});
