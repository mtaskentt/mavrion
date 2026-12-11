import fs from "node:fs";
import { TronWeb } from "tronweb";

const CONTRACT = "TH9T7zTM4frFHSTVYprr4hiSR13bFmr8Qw";
const HOST = "https://api.shasta.trongrid.io";
const artifactPath = "build/contracts/MAVR.json";

if (!fs.existsSync(artifactPath)) throw new Error("Missing TronBox artifact; run TronBox compile first.");
const artifact = JSON.parse(fs.readFileSync(artifactPath, "utf8"));
const strip = (v) => (v || "").replace(/^0x/, "").toLowerCase();
const deployed = strip(artifact.deployedBytecode || artifact.evm?.deployedBytecode?.object);
const creation = strip(artifact.bytecode || artifact.evm?.bytecode?.object);
if (!deployed || !creation) throw new Error("Artifact is missing creation or runtime bytecode.");

const tronWeb = new TronWeb({ fullHost: HOST });
const hexAddress = tronWeb.address.toHex(CONTRACT).replace(/^0x/, "");
const response = await fetch(`${HOST}/wallet/getcontract`, {
  method: "POST",
  headers: { "content-type": "application/json" },
  body: JSON.stringify({ value: hexAddress })
});
if (!response.ok) throw new Error(`Shasta RPC HTTP ${response.status}`);
const onchainContract = await response.json();

const candidates = Object.fromEntries(
  Object.entries(onchainContract)
    .filter(([key, value]) => typeof value === "string" && /byte|code/i.test(key))
    .map(([key, value]) => [key, strip(value)])
);
const report = {
  contract: CONTRACT,
  compiler: artifact.compiler?.version || "unknown",
  artifactCreationLength: creation.length,
  artifactRuntimeLength: deployed.length,
  chainCodeFields: Object.fromEntries(Object.entries(candidates).map(([k,v]) => [k,v.length])),
  exactRuntimeMatches: Object.entries(candidates).filter(([,v]) => v === deployed).map(([k]) => k),
  exactCreationMatches: Object.entries(candidates).filter(([,v]) => v === creation).map(([k]) => k),
  chainResponseKeys: Object.keys(onchainContract)
};
console.log(JSON.stringify(report, null, 2));
if (!report.exactRuntimeMatches.length && !report.exactCreationMatches.length) {
  console.log("No exact match in getcontract code fields; inspect TRON runtime-code endpoint next.");
}
