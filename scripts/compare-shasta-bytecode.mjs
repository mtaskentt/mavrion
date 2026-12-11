import fs from "node:fs";
import { TronWeb } from "tronweb";

const CONTRACT = "TH9T7zTM4frFHSTVYprr4hiSR13bFmr8Qw";
const HOST = "https://api.shasta.trongrid.io";
const artifactPath = "build/contracts/MAVR.json";

if (!fs.existsSync(artifactPath)) {
  throw new Error(`Missing ${artifactPath}; run TronBox compile first.`);
}

const artifact = JSON.parse(fs.readFileSync(artifactPath, "utf8"));
const deployed = artifact.deployedBytecode?.replace(/^0x/, "") ||
  artifact.evm?.deployedBytecode?.object?.replace(/^0x/, "");
if (!deployed) throw new Error("TronBox artifact has no deployed runtime bytecode.");

const tronWeb = new TronWeb({ fullHost: HOST });
const hexAddress = tronWeb.address.toHex(CONTRACT).replace(/^0x/, "");
const response = await fetch(`${HOST}/wallet/getcontract`, {
  method: "POST",
  headers: { "content-type": "application/json" },
  body: JSON.stringify({ value: hexAddress })
});
if (!response.ok) throw new Error(`Shasta RPC HTTP ${response.status}`);
const onchainContract = await response.json();
const onchain = (onchainContract.bytecode || "").replace(/^0x/, "");
if (!onchain) throw new Error("Shasta RPC returned no deployed bytecode.");

const normalize = (value) => value.toLowerCase().replace(/^0+/, "");
const match = normalize(deployed) === normalize(onchain);
console.log(JSON.stringify({
  contract: CONTRACT,
  compiler: artifact.compiler?.version || "see TronBox compile log",
  tronboxRuntimeBytecodeLength: deployed.length,
  onchainRuntimeBytecodeLength: onchain.length,
  exactRuntimeBytecodeMatch: match
}, null, 2));
if (!match) process.exitCode = 1;
