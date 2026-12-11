import { TronWeb } from "tronweb";
import { readFile } from "node:fs/promises";

// Read-only Mainnet preflight: no signing, broadcasting, or TRX spending.
const apiKey = process.env.TRON_PRO_API_KEY?.trim();
const tronWeb = new TronWeb({
  fullHost: "https://api.trongrid.io",
  headers: apiKey ? { "TRON-PRO-API-KEY": apiKey } : {}
});
const wallets = {
  founder: process.env.MAVR_FOUNDER_WALLET?.trim(),
  community: process.env.MAVR_COMMUNITY_WALLET?.trim(),
  treasury: process.env.MAVR_TREASURY_WALLET?.trim(),
  development: process.env.MAVR_DEVELOPMENT_WALLET?.trim(),
  liquidity: process.env.MAVR_LIQUIDITY_WALLET?.trim(),
  strategic: process.env.MAVR_STRATEGIC_WALLET?.trim()
};
const deployer = process.env.MAVR_DEPLOYER_ADDRESS?.trim();

if (!deployer || !tronWeb.isAddress(deployer)) {
  throw new Error("Set MAVR_DEPLOYER_ADDRESS to the public TRON address that will deploy the contract.");
}
const missing = Object.entries(wallets).filter(([, value]) => !value).map(([key]) => key);
if (missing.length) throw new Error("Missing allocation addresses: " + missing.join(", "));

const entries = Object.entries(wallets);
const normalized = entries.map(([role, address]) => {
  if (!tronWeb.isAddress(address)) throw new Error(role + " is not a valid TRON address.");
  return tronWeb.address.toHex(address);
});
if (new Set(normalized).size !== 6) throw new Error("The six allocation wallets must be distinct.");
if (tronWeb.address.toHex(wallets.founder) !== tronWeb.address.toHex(deployer)) {
  throw new Error("MAVR_DEPLOYER_ADDRESS must match MAVR_FOUNDER_WALLET in this launch configuration.");
}

const artifactPath = new URL("../build/contracts/MAVR.json", import.meta.url);
const artifact = JSON.parse(await readFile(artifactPath, "utf8"));
if (!Array.isArray(artifact.abi) || !/^(0x)?[0-9a-fA-F]+$/.test(artifact.bytecode ?? "")) {
  throw new Error("Compiled MAVR artifact missing. Run npm run compile:tron first.");
}
const constructor = artifact.abi.find((item) => item.type === "constructor");
if (!constructor || constructor.inputs?.length !== 6 ||
    constructor.inputs.some((input) => input.type !== "address")) {
  throw new Error("Compiled constructor does not match the required six-address allocation design.");
}

// Keep unauthenticated TronGrid traffic low: read the block, pause briefly,
// then read the deployer balance. An optional API key may be supplied locally.
const block = await tronWeb.trx.getCurrentBlock();
await new Promise((resolve) => setTimeout(resolve, 1_100));
const balanceSun = await tronWeb.trx.getBalance(deployer);
const blockNumber = block?.block_header?.raw_data?.number;
if (blockNumber === undefined || blockNumber === null) {
  throw new Error("Could not read a current TRON Mainnet block.");
}
const balance = BigInt(balanceSun.toString());
const bytecodeBytes = artifact.bytecode.replace(/^0x/, "").length / 2;

console.log("MAVRION MAINNET READ-ONLY PREFLIGHT: PASSED");
console.log("Network: TRON Mainnet (TronGrid Mainnet endpoint)");
console.log("Latest block: " + blockNumber);
console.log("Public deployer: " + deployer);
console.log("Current deployer balance: " + (Number(balance) / 1_000_000).toFixed(6) + " TRX");
console.log("Deployer equals founder allocation wallet: yes");
console.log("Six distinct allocation addresses: valid");
console.log("Constructor: six address arguments");
console.log("Token: MAVRION (MAVR), 150,000,000 fixed supply, 18 decimals");
console.log("Compiled creation bytecode: " + bytecodeBytes + " bytes");
console.log("No transaction was created, signed, or broadcast. No TRX was spent.");
console.log("This preflight is not a security audit, legal approval, or final Energy estimate.");
