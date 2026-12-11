import { TronWeb } from "tronweb";
import { readFile } from "node:fs/promises";

// This preflight is read-only: it does not sign, broadcast, or spend TRX.
const tronWeb = new TronWeb({ fullHost: "https://api.trongrid.io" });
const wallets = {
  founder: process.env.MAVR_FOUNDER_WALLET,
  community: process.env.MAVR_COMMUNITY_WALLET,
  treasury: process.env.MAVR_TREASURY_WALLET,
  development: process.env.MAVR_DEVELOPMENT_WALLET,
  liquidity: process.env.MAVR_LIQUIDITY_WALLET,
  strategic: process.env.MAVR_STRATEGIC_WALLET
};
const deployer = process.env.MAVR_DEPLOYER_ADDRESS;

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

const [block, balanceSun] = await Promise.all([
  tronWeb.trx.getCurrentBlock(),
  tronWeb.trx.getBalance(deployer)
]);
if (!block?.block_header?.raw_data?.number) throw new Error("Could not read a current TRON Mainnet block.");
const balance = BigInt(balanceSun.toString());
const bytecodeBytes = artifact.bytecode.replace(/^0x/, "").length / 2;

console.log("MAVRION MAINNET READ-ONLY PREFLIGHT: PASSED");
console.log("Network: TRON Mainnet (TronGrid Mainnet endpoint)");
console.log("Latest block: " + block.block_header.raw_data.number);
console.log("Public deployer: " + deployer);
console.log("Current deployer balance: " + (Number(balance) / 1_000_000).toFixed(6) + " TRX");
console.log("Six distinct allocation addresses: valid");
console.log("Constructor: six address arguments");
console.log("Token: MAVRION (MAVR), 150,000,000 fixed supply, 18 decimals");
console.log("Compiled creation bytecode: " + bytecodeBytes + " bytes");
console.log("No transaction was created, signed, or broadcast. No TRX was spent.");
console.log("This preflight is not a security audit, legal approval, or final Energy estimate.");
