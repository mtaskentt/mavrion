import fs from "node:fs";
import { TronWeb } from "tronweb";

const CONTRACT = "TH9T7zTM4frFHSTVYprr4hiSR13bFmr8Qw";
const HOST = "https://api.shasta.trongrid.io";
const artifact = JSON.parse(fs.readFileSync("build/contracts/MAVR.json", "utf8"));
const strip = (v) => (v || "").replace(/^0x/, "").toLowerCase();
const creation = strip(artifact.bytecode || artifact.evm?.bytecode?.object);
const runtime = strip(artifact.deployedBytecode || artifact.evm?.deployedBytecode?.object);
const tronWeb = new TronWeb({ fullHost: HOST });
const value = tronWeb.address.toHex(CONTRACT).replace(/^0x/, "");
const response = await fetch(`${HOST}/wallet/getcontract`, {
  method: "POST", headers: { "content-type": "application/json" },
  body: JSON.stringify({ value })
});
if (!response.ok) throw new Error(`Shasta RPC HTTP ${response.status}`);
const contract = await response.json();
const chain = strip(contract.bytecode);
let common = 0;
while (common < Math.min(creation.length, chain.length) && creation[common] === chain[common]) common++;
const report = {
  contract: CONTRACT,
  compiler: artifact.compiler?.version || "unknown",
  creationBytecodeLength: creation.length,
  chainBytecodeLength: chain.length,
  runtimeBytecodeLength: runtime.length,
  exactCreationMatch: chain === creation,
  chainStartsWithCreation: chain.startsWith(creation),
  creationStartsWithChain: creation.startsWith(chain),
  commonPrefixCharacters: common,
  firstDifferenceAtByte: Math.floor(common / 2),
  chainTail: chain.slice(-160),
  artifactCreationTail: creation.slice(-160),
  chainHead: chain.slice(0, 100),
  artifactCreationHead: creation.slice(0, 100),
  codeHash: contract.code_hash || null
};
console.log(JSON.stringify(report, null, 2));
