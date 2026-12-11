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
  throw new Error("TRON_PRIVATE_KEY must be a 64-character Shasta-only private key. Never use a Mainnet key.");
}
const missing = Object.entries(walletEnv).filter(([, value]) => !value).map(([name]) => name);
if (missing.length) throw new Error("Missing allocation addresses: " + missing.join(", "));

const tronWeb = new TronWeb({ fullHost: "https://api.shasta.trongrid.io", privateKey });
const deployer = tronWeb.address.fromPrivateKey(privateKey);
if (!deployer) throw new Error("Could not derive deployer address from the local key.");

const wallets = Object.entries(walletEnv);
const normalized = [];
for (const [name, address] of wallets) {
  if (!tronWeb.isAddress(address)) throw new Error(name + " allocation address is invalid.");
  normalized.push(tronWeb.address.toHex(address));
}
if (new Set(normalized).size !== normalized.length) throw new Error("Allocation wallets must be six distinct addresses.");

const artifactPath = new URL("../build/contracts/MAVR.json", import.meta.url);
const artifact = JSON.parse(await readFile(artifactPath, "utf8"));
if (!Array.isArray(artifact.abi) || !/^(0x)?[0-9a-fA-F]+$/.test(artifact.bytecode ?? "")) {
  throw new Error("Missing compiled MAVR artifact. Run npm run compile:tron first.");
}

const [chainInfo, balanceSun] = await Promise.all([
  tronWeb.trx.getNodeInfo(),
  tronWeb.trx.getBalance(deployer)
]);
const balance = BigInt(balanceSun.toString());
const trx = Number(balance) / 1_000_000;

console.log("MAVRION SHASTA PREFLIGHT — NO TRANSACTION WILL BE SENT");
console.log("RPC: https://api.shasta.trongrid.io");
console.log("Deployer address: " + deployer);
console.log("Shasta balance: " + trx.toFixed(6) + " TRX");
console.log("Allocation addresses: six valid, distinct TRON addresses");
console.log("Compiled MAVR artifact: present");
if (!chainInfo) throw new Error("Could not retrieve Shasta node information.");
if (balance === 0n) throw new Error("Deployer has zero TRX on Shasta. Fund with testnet TRX before deployment.");
if (trx < 1000) {
  console.log("NOTICE: Balance is below the configured 1,000 TRX feeLimit cap. This cap is not the expected fee; check current network energy/bandwidth requirements before deployment.");
} else {
  console.log("Balance covers the configured feeLimit cap in principle; actual fee depends on available Energy/Bandwidth.");
}
console.log("Preflight passed. This script did not sign or broadcast a transaction.");
