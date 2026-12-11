import { TronWeb } from "tronweb";
import { readFile } from "node:fs/promises";

const MAINNET_RPC = "https://api.trongrid.io";
const BROADCAST_FLAG = "--broadcast";
const REQUIRED_CONFIRMATION = "DEPLOY_MAVR_TO_TRON_MAINNET";

const privateKey = process.env.TRON_PRIVATE_KEY?.trim();
const confirmation = process.env.MAVR_MAINNET_CONFIRM;
const shouldBroadcast = process.argv.includes(BROADCAST_FLAG);
const deployer = process.env.MAVR_DEPLOYER_ADDRESS?.trim();

const walletEnv = {
  founder: process.env.MAVR_FOUNDER_WALLET,
  community: process.env.MAVR_COMMUNITY_WALLET,
  treasury: process.env.MAVR_TREASURY_WALLET,
  development: process.env.MAVR_DEVELOPMENT_WALLET,
  liquidity: process.env.MAVR_LIQUIDITY_WALLET,
  strategic: process.env.MAVR_STRATEGIC_WALLET
};

const tronWeb = new TronWeb({ fullHost: MAINNET_RPC });
if (!deployer || !tronWeb.isAddress(deployer)) {
  throw new Error("Set MAVR_DEPLOYER_ADDRESS to the public TRON address that will deploy the contract.");
}
if (shouldBroadcast && !/^[0-9a-fA-F]{64}$/.test(privateKey ?? "")) {
  throw new Error("Broadcast requires TRON_PRIVATE_KEY locally. Never put it in chat, GitHub, or a committed file.");
}
if (shouldBroadcast && confirmation !== REQUIRED_CONFIRMATION) {
  throw new Error("Mainnet broadcast blocked. Set MAVR_MAINNET_CONFIRM=DEPLOY_MAVR_TO_TRON_MAINNET locally and pass --broadcast only after independent audit, legal clearance, and explicit owner approval.");
}

const missing = Object.entries(walletEnv).filter(([, value]) => !value).map(([name]) => name);
if (missing.length) throw new Error("Missing allocation addresses: " + missing.join(", "));

const wallets = Object.values(walletEnv);
const normalized = wallets.map((address, index) => {
  if (!tronWeb.isAddress(address)) throw new Error(Object.keys(walletEnv)[index] + " wallet is not a valid TRON address.");
  return tronWeb.address.toHex(address);
});
if (new Set(normalized).size !== wallets.length) throw new Error("All six allocation wallets must be distinct.");
if (tronWeb.address.toHex(wallets[0]) !== tronWeb.address.toHex(deployer)) {
  throw new Error("MAVR_DEPLOYER_ADDRESS must match MAVR_FOUNDER_WALLET for this launch configuration.");
}

if (privateKey) {
  const derived = tronWeb.address.fromPrivateKey(privateKey);
  if (!derived || tronWeb.address.toHex(derived) !== tronWeb.address.toHex(deployer)) {
    throw new Error("The locally supplied private key does not match MAVR_DEPLOYER_ADDRESS.");
  }
}
if (shouldBroadcast) tronWeb.setPrivateKey(privateKey);

const artifactPath = new URL("../build/contracts/MAVR.json", import.meta.url);
const artifact = JSON.parse(await readFile(artifactPath, "utf8"));
if (!Array.isArray(artifact.abi) || !/^(0x)?[0-9a-fA-F]+$/.test(artifact.bytecode ?? "")) {
  throw new Error("Missing compiled MAVR artifact. Run npm run compile:tron first.");
}
const constructor = artifact.abi.find((item) => item.type === "constructor");
if (!constructor || constructor.inputs?.length !== 6 || constructor.inputs.some((input) => input.type !== "address")) {
  throw new Error("Compiled constructor does not match the six-address allocation design.");
}

const balanceSun = await tronWeb.trx.getBalance(deployer);
const balance = BigInt(balanceSun.toString());
if (shouldBroadcast && balance === 0n) throw new Error("Mainnet deployer has zero TRX; broadcast stopped.");
const balanceTrx = Number(balance) / 1_000_000;

console.log("MAVRION MAINNET DEPLOYMENT");
console.log("Network endpoint: " + MAINNET_RPC);
console.log("Deployer: " + deployer);
console.log("Deployer balance: " + balanceTrx.toFixed(6) + " TRX");
console.log("Recipients: six valid, distinct addresses");
console.log("Supply: 150,000,000 MAVR (18 decimals)");
console.log("Broadcast enabled: " + shouldBroadcast);

const transaction = await tronWeb.transactionBuilder.createSmartContract(
  {
    abi: artifact.abi,
    bytecode: artifact.bytecode,
    feeLimit: 1_000_000_000,
    callValue: 0,
    parameters: wallets
  },
  deployer
);

if (!shouldBroadcast) {
  console.log("PREVIEW ONLY — no private key required; no transaction signed or broadcast.");
  console.log("Unsigned deployment transaction:");
  console.log(JSON.stringify(transaction));
  console.log("Review the transaction and current Energy/Bandwidth cost before any Mainnet deployment.");
  process.exit(0);
}

const signed = await tronWeb.trx.sign(transaction, privateKey);
if (!signed?.txID) throw new Error("Signed transaction has no txID; broadcast stopped.");
const broadcast = await tronWeb.trx.sendRawTransaction(signed);
if (!broadcast?.result) {
  throw new Error("Mainnet broadcast was not accepted: " + JSON.stringify(broadcast) + ". Check txID before retrying: " + signed.txID);
}
console.log("Broadcast accepted. txID: " + signed.txID);
console.log("Waiting for solidified execution receipt. Do not redeploy if outcome is unknown.");

const wait = (ms) => new Promise((resolve) => setTimeout(resolve, ms));
const deadline = Date.now() + 240_000;
let receipt;
while (Date.now() < deadline) {
  try {
    const info = await tronWeb.trx.getTransactionInfo(signed.txID);
    if (info && Object.keys(info).length) {
      receipt = info;
      break;
    }
  } catch {}
  await wait(3000);
}
if (!receipt) throw new Error("Receipt outcome UNKNOWN. Do not redeploy. Check txID: " + signed.txID);
if (receipt.result === "FAILED" || receipt.receipt?.result !== "SUCCESS") {
  throw new Error("Mainnet execution failed. txID: " + signed.txID + "; result: " + (receipt.receipt?.result ?? receipt.result ?? "unknown"));
}
const contractAddress = tronWeb.address.fromHex(receipt.contract_address ?? "");
if (!contractAddress) throw new Error("Successful receipt has no valid contract address. txID: " + signed.txID);

const deployed = await tronWeb.trx.getContract(contractAddress);
if (!deployed?.bytecode) throw new Error("Receipt succeeded but contract bytecode is not indexed. Do not redeploy. txID: " + signed.txID);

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
const asBigInt = (value) => BigInt(value.toString());
const verified = name === "MAVRION" && symbol === "MAVR" &&
  Number(decimals) === 18 && asBigInt(totalSupply) === 150_000_000n * 10n ** 18n &&
  balances.every((value, index) => asBigInt(value) === expected[index]);
if (!verified) throw new Error("On-chain token metadata or allocation verification failed. Do not announce. txID: " + signed.txID);

console.log("MAINNET DEPLOYMENT VERIFIED");
console.log("Contract: " + contractAddress);
console.log("Transaction: " + signed.txID);
console.log("Solidified block: " + receipt.blockNumber);
console.log("Fee (SUN): " + (receipt.fee ?? "not reported"));
