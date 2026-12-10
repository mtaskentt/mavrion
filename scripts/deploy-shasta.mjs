import { TronWeb } from "tronweb";
import { readFile } from "node:fs/promises";

const privateKey = process.env.TRON_PRIVATE_KEY;
const founderWallet = process.env.MAVR_FOUNDER_WALLET;

if (!/^[0-9a-fA-F]{64}$/.test(privateKey ?? "")) {
  throw new Error("Set TRON_PRIVATE_KEY to the 64-character private key of a dedicated Shasta test wallet.");
}
if (!founderWallet) {
  throw new Error("Set MAVR_FOUNDER_WALLET to the public TRON address that will receive the full supply.");
}

const tronWeb = new TronWeb({
  fullHost: "https://api.shasta.trongrid.io",
  privateKey
});

try {
  tronWeb.address.toHex(founderWallet);
} catch {
  throw new Error("MAVR_FOUNDER_WALLET must be a valid TRON address.");
}

const artifactPath = new URL("../build/contracts/MAVR.json", import.meta.url);
const artifact = JSON.parse(await readFile(artifactPath, "utf8"));
if (!Array.isArray(artifact.abi) || !/^(0x)?[0-9a-fA-F]+$/.test(artifact.bytecode ?? "")) {
  throw new Error("MAVR artifact is missing a valid ABI or bytecode. Run npm run compile:tron first.");
}

console.log("Deploying MAVRION to TRON Shasta only.");
console.log("Founder address validated. Private key will not be printed.");

const deployed = await tronWeb.contract().new({
  abi: artifact.abi,
  bytecode: artifact.bytecode,
  feeLimit: 1_000_000_000,
  callValue: 0,
  parameters: [founderWallet]
});

const contractAddress = tronWeb.address.fromHex(deployed.address);

const wait = (milliseconds) => new Promise((resolve) => setTimeout(resolve, milliseconds));
let contractAvailable = false;
for (let attempt = 1; attempt <= 30; attempt++) {
  try {
    const onChainContract = await tronWeb.trx.getContract(contractAddress);
    if (onChainContract?.bytecode) {
      contractAvailable = true;
      break;
    }
  } catch {
    // The Shasta node may need a short time to index the deployment.
  }
  if (attempt < 30) await wait(2000);
}
if (!contractAvailable) {
  throw new Error(`Shasta node did not confirm contract bytecode at ${contractAddress}. Check the deployment transaction before retrying.`);
}

const contract = await tronWeb.contract(artifact.abi, contractAddress);
const expectedSupply = 150_000_000n * 10n ** 18n;
const [name, symbol, decimals, totalSupply, founderBalance] = await Promise.all([
  contract.name().call(),
  contract.symbol().call(),
  contract.decimals().call(),
  contract.totalSupply().call(),
  contract.balanceOf(founderWallet).call()
]);

const toBigInt = (value) => BigInt(value.toString());
if (
  name !== "MAVRION" ||
  symbol !== "MAVR" ||
  Number(decimals) !== 18 ||
  toBigInt(totalSupply) !== expectedSupply ||
  toBigInt(founderBalance) !== expectedSupply
) {
  throw new Error("On-chain verification failed. Do not announce or distribute this deployment.");
}

console.log("Shasta deployment and full founder allocation checks passed.");
console.log(`MAVR contract: ${contractAddress}`);
