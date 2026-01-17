import { HardhatRuntimeEnvironment } from "hardhat/types";
import { DeployFunction } from "hardhat-deploy/types";

/**
 * Deploys a contract named "CrowdFund" using the deployer account.
 *
 * @param hre HardhatRuntimeEnvironment object.
 */
const deployCrowdFund: DeployFunction = async function (hre: HardhatRuntimeEnvironment) {
  const { deployer } = await hre.getNamedAccounts();
  const { deploy } = hre.deployments; // 只保留 deploy，删除 get

  await deploy("CrowdFund", {
    from: deployer,
    args: [], // 空数组，不是 [fundingRecipient.address]
    log: true,
    autoMine: true,
  });
};

export default deployCrowdFund;

deployCrowdFund.tags = ["CrowdFund"];
