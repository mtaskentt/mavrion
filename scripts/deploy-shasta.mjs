import { TronWeb } from "tronweb";
import { readFile } from "node:fs/promises";

const privateKey = process.env.TRON_PRIVATE_KEY;
const walletEnv = {
  founder: process.env.MAVR_FOUNDER_WALLET,
  community: process.env.MAVR_COMMUNITY_WALLET,
  treasury: process.env.MAVR_TREASURY_WALLET,
  development: process.env.MAVR_DEVELOPMENT_WALLET,
  liquidity: process.env.MAVR_LIQUIDITY_WALLET,
  strategic: process.env.MAVR_STRATEGIC_WALLET
};

if (!/^[0-9a-fA-F]{64}$/.test(privateKey ?? "")) {
  throw new Error("Set TRON_PRIVATE_KEY to a 64-character key for a dedicated Shasta test deployer. Never use a production key here.");
}

const missing = Object.entries(walletEnv).filter(([, value]) => !value).map(([name]) => name);
if (missing.length) {
  throw new Error("Missing public wallet addresses in .env: " + missing.join(", "));
}

const tronWeb = new TronWeb({
  fullHost: "https://api.shasta.trongrid.io",
  privateKey
});

const wallets = Object.values(walletEnv);
for (const [name, address] of Object.entries(walletEnv)) {
  try {
    if (!tronWeb.isAddress(address)) throw new Error("invalid");
    tronWeb.address.toHex(address);
  } catch {
    throw new Error(name + " wallet is not a valid TRON address.");
  }
}
const normalized = wallets.map((address) => tronWeb.address.toHex(address));
if (new Set(normalized).size !== normalized.length) {
  throw new Error("All six allocation wallets must be distinct. No deployment was attempted.");
}

const artifactPath = new URL("../build/contracts/MAVR.json", import.meta.url);
const artifact = JSON.parse(await readFile(artifactPath, "utf8"));
if (!Array.isArray(artifact.abi) || !/^(0x)?[0-9a-fA-F]+$/.test(artifact.bytecode ?? "")) {
  throw new Error("MAVR artifact is missing a valid ABI or bytecode. Run npm run compile:tron first.");
}

console.log("Deploying MAVRION to TRON Shasta only.");
console.log("Six public allocation addresses validated. Private key will not be printed.");

const deployed = await tronWeb.contract().new({
  abi: artifact.abi,
  bytecode: artifact.bytecode,
  feeLimit: 1_000_000_000,
  callValue: 0,
  parameters: wallets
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
    // The Shasta node may need time to index the deployment.
  }
  if (attempt < 30) await wait(2000);
}
if (!contractAvailable) {
  throw new Error("Shasta node did not confirm contract bytecode at " + contractAddress + ". Check the deployment transaction before retrying.");
}

const contract = await tronWeb.contract(artifact.abi, contractAddress);
const expected = [
  37_500_000n * 10n ** 18n,
  37_500_000n * 10n ** 18n,
  22_500_000n * 10n ** 18n,
  22_500_000n * 10n ** 18n,
  22_500_000n * 10n ** 18n,
  7_500_000n * 10n ** 18n
];
const [name, symbol, decimals, totalSupply, ...balances] = await Promise.all([
  contract.name().call(),
  contract.symbol().call(),
  contract.decimals().call(),
  contract.totalSupply().call(),
  ...wallets.map((wallet) => contract.balanceOf(wallet).call())
]);
const toBigInt = (value) => BigInt(value.toString());
const verified =
  name === "MAVRION" &&
  symbol === "MAVR" &&
  Number(decimals) === 18 &&
  toBigInt(totalSupply) === 150_000_000n * 10n ** 18n &&
  balances.every((balance, index) => toBigInt(balance) === expected[index]);

if (!verified) {
  throw new Error("On-chain allocation verification failed. Do not announce or distribute this deployment.");
}

console.log("Shasta deployment and all six allocation checks passed.");
console.log("MAVR contract: " + contractAddress);
