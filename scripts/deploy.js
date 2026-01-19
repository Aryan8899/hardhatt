const hre = require("hardhat");

async function main() {
  const SimpleStorage = await hre.ethers.getContractFactory("SimpleStorage");

  const constructorArg = 100;

  // 🔹 Deploy
  const contract = await SimpleStorage.deploy(constructorArg);
  await contract.waitForDeployment();

  const address = await contract.getAddress();
  console.log("SimpleStorage deployed to:", address);

  // 🔹 Small wait (important for BscScan indexing)
  console.log("Waiting before verification...");
  await new Promise((resolve) => setTimeout(resolve, 30000)); // 30 sec

  // 🔹 Verify
  try {
    await hre.run("verify:verify", {
      address: address,
      constructorArguments: [constructorArg],
    });
    console.log("Contract verified successfully ✅");
  } catch (err) {
    if (err.message.includes("Already Verified")) {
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
