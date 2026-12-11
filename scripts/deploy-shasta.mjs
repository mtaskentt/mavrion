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

const deployerAddress = tronWeb.address.fromPrivateKey(privateKey);
if (!deployerAddress) {
  throw new Error("Could not derive the Shasta deployer address from the configured test key.");
}

console.log("Preparing MAVRION deployment on TRON Shasta only.");
console.log("Six public allocation addresses validated. Private key will not be printed.");

// Build, sign and broadcast explicitly so the deployment txID is retained for receipt checks.
const transaction = await tronWeb.transactionBuilder.createSmartContract(
  {
    abi: artifact.abi,
    bytecode: artifact.bytecode,
    feeLimit: 1_000_000_000,
    callValue: 0,
    parameters: wallets
  },
  deployerAddress
);
const signedTransaction = await tronWeb.trx.sign(transaction, privateKey);
const txID = signedTransaction.txID;
if (!txID) {
  throw new Error("Signed deployment transaction has no txID. No broadcast was attempted.");
}

const broadcast = await tronWeb.trx.sendRawTransaction(signedTransaction);
if (!broadcast?.result) {
  throw new Error("Shasta rejected the deployment broadcast: " + JSON.stringify(broadcast));
}

console.log("Deployment broadcast accepted. Waiting for a solidified execution receipt.");
console.log("Deployment transaction: " + txID);

const wait = (milliseconds) => new Promise((resolve) => setTimeout(resolve, milliseconds));
const receiptDeadline = Date.now() + 180_000;
let receipt;
while (Date.now() < receiptDeadline) {
  try {
    const info = await tronWeb.trx.getTransactionInfo(txID);
    if (info && Object.keys(info).length > 0) {
      receipt = info;
      break;
    }
  } catch {
    // The Solidity node may not have indexed the transaction yet.
  }
  await wait(3000);
}

if (!receipt) {
  throw new Error(
    "No solidified receipt was returned within 180 seconds. Outcome is UNKNOWN; do not redeploy. Check this txID first: " + txID
  );
}

if (receipt.result === "FAILED" || receipt.receipt?.result !== "SUCCESS") {
  throw new Error(
    "Shasta deployment execution did not succeed. txID: " + txID +
    "; result: " + (receipt.result ?? "not reported") +
    "; receipt: " + (receipt.receipt?.result ?? "not reported") +
    "; message: " + (receipt.resMessage ?? "none")
  );
}

const contractAddress = tronWeb.address.fromHex(receipt.contract_address ?? "");
if (!contractAddress) {
  throw new Error("Solidified receipt did not contain a valid contract address. txID: " + txID);
}

const expectedTxAddress = signedTransaction.contract_address
  ? tronWeb.address.fromHex(signedTransaction.contract_address)
  : contractAddress;
if (tronWeb.address.toHex(contractAddress) !== tronWeb.address.toHex(expectedTxAddress)) {
  throw new Error("Receipt contract address does not match the signed deployment transaction. txID: " + txID);
}

let onChainContract;
for (let attempt = 1; attempt <= 30; attempt++) {
  try {
    onChainContract = await tronWeb.trx.getContract(contractAddress);
    if (onChainContract?.bytecode) break;
  } catch {
    // The Shasta node may need time to index the deployed contract.
  }
  onChainContract = undefined;
  if (attempt < 30) await wait(2000);
}
if (!onChainContract?.bytecode) {
  throw new Error("Solidified deployment receipt succeeded, but contract bytecode is not yet indexed. Do not redeploy. txID: " + txID);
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
  throw new Error("On-chain allocation verification failed. Do not announce or distribute this deployment. txID: " + txID);
}

console.log("Shasta solidified receipt and all six allocation checks passed.");
console.log("MAVR contract: " + contractAddress);
console.log("Deployment txID: " + txID);
console.log("Receipt block: " + receipt.blockNumber);
console.log("Receipt fee (SUN): " + (receipt.fee ?? "not reported"));
