const hre = require("hardhat");

async function main() {
  console.log("开始部署 RedEnvelope 合约...");

  const RedEnvelope = await hre.ethers.getContractFactory("RedEnvelope");
  const redEnvelope = await RedEnvelope.deploy();

  await redEnvelope.waitForDeployment();

  const address = await redEnvelope.getAddress();
  console.log("RedEnvelope 合约已部署到:", address);

  // 如果配置了验证，则验证合约
  if (hre.network.name !== "hardhat" && process.env.ETHERSCAN_API_KEY) {
    console.log("等待区块确认...");
    await new Promise(resolve => setTimeout(resolve, 30000));
    
    try {
      await hre.run("verify:verify", {
        address: address,
        constructorArguments: [],
      });
      console.log("合约验证成功!");
    } catch (error) {
      console.log("合约验证失败:", error.message);
    }
  }
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });

