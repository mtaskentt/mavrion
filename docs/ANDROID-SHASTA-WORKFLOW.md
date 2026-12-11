# MAVRION — Android-only Shasta workflow

This guide is for an Android phone. It keeps the existing six-allocation candidate and the Shasta-only deployment path. It does not authorize or perform a Mainnet deployment.

## Important safety rules

- Never send a private key, seed phrase, recovery phrase, wallet backup or `.env` file to ChatGPT, GitHub, Telegram, screenshots or another person.
- Create a fresh wallet used only for Shasta testing. Never import a Mainnet wallet's private key into Termux.
- The six recipient addresses are public, but check each one in the wallet app. A valid address does not prove who controls it.
- Do not proceed to deployment if any wallet address or network shown on screen is unexpected.
- Shasta TRX is test currency and has no Mainnet value.

## 1. Install Termux from an official source

Use the Termux project's official installation guidance:
https://github.com/termux/termux-app

The project currently recommends installing from F-Droid or its official GitHub Releases. Do not install APKs from random download sites. If installing Termux plugins, they must come from the same signing source as the main Termux app.

## 2. Prepare the Android terminal

Open Termux and run these commands one at a time:

```bash
pkg update && pkg upgrade
pkg install git nodejs-lts
node --version
npm --version
git --version
```

TronBox 4.x requires Node.js 20 or newer. If `node --version` is below 20, stop and resolve the Node version before continuing.

## 3. Download the MAVRION branch

```bash
git clone https://github.com/mtaskentt/mavrion.git
cd mavrion
git checkout feature/mavr-fixed-allocation-trc20
npm install
```

If `npm install` fails due to an Android/Termux native dependency, do not install unknown APKs or binaries. Stop and share only the error text (remove any private information). GitHub Actions already runs the project compilation and tests in a supported Linux environment.

## 4. Create a dedicated Shasta-only wallet

Create a new wallet in a trusted wallet app specifically for Shasta testing. Do not use a wallet holding real assets. Keep its recovery phrase offline and private. Switch to the Shasta network if the wallet supports it, and copy only its public address.

Obtain free test TRX from the official TRON developer guide:
https://developers.tron.network/docs/getting-testnet-tokens-on-tron

The guide currently lists the Shasta faucet:
https://shasta.tronex.io/join/getJoinPage

Only send test TRX to the new Shasta wallet address. Never send real TRX for this test.

## 5. Set up local environment variables

In the Termux project directory:

```bash
cp .env.example .env
nano .env
```

Enter the Shasta-only private key and the six public recipient addresses in the corresponding fields. The private key must stay only in this local, untracked file. The repository's `.gitignore` excludes `.env`.

Do not paste the contents of the file into chat. Do not take or share screenshots showing the private key.

## 6. Run the no-transaction preflight

```bash
npm run preflight:shasta
```

This command compiles the TRON artifact, derives the deployer address locally, checks the six public addresses, checks the Shasta connection and test balance, and sends no transaction.

If it fails, stop. Share only the error text after checking that it contains no key, seed phrase or sensitive data.

## 7. Deployment is a separate approval step

Only after the preflight succeeds and the wallet/network/recipient addresses have been manually checked should the Shasta deployment be considered.

The deployment command is:

```bash
npm run deploy:shasta
```

It signs and broadcasts a testnet transaction using the local Shasta-only key. Do not run it until you intentionally approve that testnet deployment. Its configured 1,000 TRX feeLimit is a maximum energy-fee cap, not a guaranteed or expected actual fee. Network resource requirements can change.

If the transaction result is uncertain, do not run the deployment again. First inspect the transaction ID to avoid creating a duplicate contract.

## What Android cannot replace

- Foundry's Solidity unit tests and CI checks are already run by GitHub Actions; no need to force-install Foundry on the phone.
- The Android terminal workflow is optional. If native dependencies prevent TronBox from installing, continue code work through GitHub and CI; do not compromise phone security.
- A successful Shasta test is not a security audit or legal approval.
- No Mainnet deployment, token sale, liquidity pool, listing or real-asset transfer is included in this process.
