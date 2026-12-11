import fs from "node:fs";
import solc from "solc";
import { TronWeb } from "tronweb";

const CONTRACT = "TH9T7zTM4frFHSTVYprr4hiSR13bFmr8Qw";
const FOUNDER = "TAZarhoVvo42DhWQ2q69hP5k1Bw372XU2o";
const HOST = "https://api.shasta.trongrid.io";
const source = fs.readFileSync("contracts/MAVR.sol", "utf8");
const input = {
  language: "Solidity",
  sources: { "MAVR.sol": { content: source } },
  settings: {
    optimizer: { enabled: true, runs: 200 },
    evmVersion: "istanbul",
    outputSelection: { "*": { "*": ["abi", "evm.bytecode.object"] } }
  }
};
const output = JSON.parse(solc.compile(JSON.stringify(input)));
const errors = (output.errors || []).filter((x) => x.severity === "error");
if (errors.length) throw new Error(errors.map((x) => x.formattedMessage).join("\n"));
const compiled = output.contracts?.["MAVR.sol"]?.MAVR?.evm?.bytecode?.object;
if (!compiled) throw new Error("Upstream solc produced no MAVR creation bytecode.");

const tronWeb = new TronWeb({ fullHost: HOST });
const founderHex = tronWeb.address.toHex(FOUNDER).replace(/^41/, "").toLowerCase();
const expectedArgs = founderHex.padStart(64, "0");
const addressHex = tronWeb.address.toHex(CONTRACT).replace(/^0x/, "");
const response = await fetch(`${HOST}/wallet/getcontract`, {
  method: "POST", headers: { "content-type": "application/json" },
  body: JSON.stringify({ value: addressHex })
});
if (!response.ok) throw new Error(`Shasta RPC HTTP ${response.status}`);
const contract = await response.json();
const chain = (contract.bytecode || "").replace(/^0x/, "").toLowerCase();
const creation = compiled.toLowerCase();
const constructorArgsPresent = chain.endsWith(expectedArgs);
const chainCreation = constructorArgsPresent ? chain.slice(0, -64) : chain;
const common = (() => {
  let i = 0;
  while (i < Math.min(creation.length, chainCreation.length) && creation[i] === chainCreation[i]) i++;
  return i;
})();
const report = {
  contract: CONTRACT,
  compiler: solc.version(),
  settings: "optimizer=200; evmVersion=istanbul",
  sourceFile: "contracts/MAVR.sol",
  compiledCreationLength: creation.length,
  onChainCreationLengthWithoutArgs: chainCreation.length,
  constructorArgsMatchFounder: constructorArgsPresent,
  exactCreationBytecodeMatch: chainCreation === creation,
  commonPrefixCharacters: common,
  firstDifferenceAtByte: Math.floor(common / 2),
  chainCodeHash: contract.code_hash || null
};
console.log(JSON.stringify(report, null, 2));
if (!report.constructorArgsMatchFounder || !report.exactCreationBytecodeMatch) process.exitCode = 1;
