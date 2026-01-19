const hre = require("hardhat");

async function main() {
  // 🔹 Constructor arguments
  const USDT_ADDRESS = "0xC24E9E5c0e4E5dd253ADD411A365AFe05e8470C8";
  const MIN_STAKE_AMOUNT = hre.ethers.parseUnits("0.1", 18); // 0.1 token (assuming 18 decimals)
  const INITIAL_OWNER = "0xEcCF9b01D426848E50Bb5A39056804070D68942A";

  // 🔹 Get contract factory
  const Staking = await hre.ethers.getContractFactory("Staking");

  // 🔹 Deploy
  const staking = await Staking.deploy(
    USDT_ADDRESS,
    MIN_STAKE_AMOUNT,
    INITIAL_OWNER
  );

  await staking.waitForDeployment();

  const address = await staking.getAddress();
  console.log("Staking deployed to:", address);

  // 🔹 Wait for BscScan indexing
  console.log("Waiting before verification...");
  await new Promise((resolve) => setTimeout(resolve, 30000));

  // 🔹 Verify
  try {
    await hre.run("verify:verify", {
      address: address,
      constructorArguments: [
        USDT_ADDRESS,
        MIN_STAKE_AMOUNT,
        INITIAL_OWNER,
      ],
    });
    console.log("Contract verified successfully ✅");
  } catch (err) {
    if (
      err.message.includes("Already Verified") ||
      err.message.includes("already verified")
    ) {
      console.log("Contract already verified ✔️");
    } else {
      console.error("Verification failed ❌", err);
    }
  }
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
