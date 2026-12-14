# MAVRION — Sale Infrastructure Foundation

**Status:** Design specification only — NOT a live sale  
**Branch:** feature/mavr-sale-infrastructure-foundation  
**Main website:** https://mtaskentt.github.io/mavrion/  
**Network target:** TRON Mainnet (not deployed)  
**Token:** MAVR, fixed supply 150,000,000, 18 decimals

## 1. Non-negotiable current status

- The repository records a Shasta testnet deployment only. It is not a Mainnet token.
- There is no Mainnet contract, public sale, payment endpoint, exchange market or funded SunSwap pool.
- This document does not authorize deployment, token transfers, public fundraising or acceptance of money.
- The existing production homepage must remain unchanged while this work is developed on a separate branch.
- Never collect or store seed phrases or private keys. Never put wallet secrets in browser code, GitHub, logs, forms or a database.

## 2. Proposed commercial model — planning assumptions, not an offer

The working model discussed by the project owner is:

- Displayed sale price candidate: 0.055 USDT per purchased MAVR.
- Conditional bonus candidate: 10% of the purchased MAVR amount.
- Effective cost if the full bonus is valid and delivered: 0.05 USDT per total MAVR received.
- Combined purchased-token plus bonus distribution ceiling: 12,500,000 MAVR.
- At a 10% bonus measured against purchased tokens, the mathematical split is:
  - Purchased tokens: 11,363,636 MAVR (rounded down to whole-token planning precision).
  - Bonus reserve: 1,136,364 MAVR.
  - Combined maximum: 12,500,000 MAVR.
- Maximum gross proceeds if every purchased token is sold at 0.055 USDT: approximately 625,000 USDT, before fees, taxes, refunds, operating costs or other obligations.
- This is a scenario, not a forecast, commitment, approved public price or promise that buyers will be found.
- The 150,000,000 total supply does not change.

### Proposed allocation sources

- Purchased tokens would be reserved from the existing 22,500,000 MAVR Treasury allocation, subject to final approval and verified Mainnet wallet custody.
- Bonus tokens would be reserved from the existing 37,500,000 MAVR Community & Ecosystem allocation, subject to final approval.
- No new tokens may be minted for the sale or bonus.
- The Shasta wallet addresses in the repository must not be assumed to be final Mainnet recipients. Mainnet wallet ownership and role must be independently verified.

## 3. Required infrastructure layers

### A. Public information page

- Clearly show the network and contract status.
- Clearly label price and bonus figures as proposed until legally approved.
- Show the maximum allocation and remaining capacity only when backed by verified records.
- Explain eligibility, bonus calculation, timing, limits, cancellation/refund terms and risk disclosures before any future activation.
- Do not display fake countdowns, fake demand, fabricated buyers, fabricated volume or guaranteed returns.

### B. Wallet connection layer

- Support wallet connection through official TronLink and Trust Wallet-compatible mechanisms only after compatibility testing.
- Connection must be optional and read-only until a legally approved sale is activated.
- Never request a recovery phrase or private key.
- Clearly show the selected network and chain ID; reject wrong-network interactions.
- Wallet connection alone must never imply a purchase or reserve tokens.

### C. Sale/order service (future backend)

A static GitHub Pages site cannot securely operate a sale ledger or protect administrative secrets. A future production sale requires a separately secured backend and database.

Minimum records:
- Order ID and creation time.
- Public buyer wallet address.
- Approved sale round/configuration version.
- Quoted price, purchased token quantity and bonus quantity.
- Payment asset, chain, transaction hash and confirmation status.
- Delivery transaction hash and delivery status.
- Refund status and audit trail.

The backend must:
- Validate chain, token contract, recipient, amount, confirmations and transaction uniqueness.
- Prevent replay/double-credit and duplicate transaction hashes.
- Use idempotent order processing and immutable audit events.
- Separate pending, confirmed, delivered, failed and refunded states.
- Never mark a payment as successful based only on a browser callback or screenshot.
- Keep personal data minimal and apply appropriate privacy/security controls.

### D. Token delivery

- Do not automatically transfer tokens from a founder wallet or a browser-held key.
- Prefer a separately governed distribution wallet and a reviewed, least-privilege signing process.
- Require human approval for exceptional transfers, refunds and configuration changes.
- Test the entire flow on a test network before any Mainnet use.
- Independently audit the delivery mechanism and access controls.

### E. Transparency dashboard

Only show values supported by on-chain records or the audited backend ledger:
- Sale allocation, confirmed sold amount and remaining amount.
- Bonus allocation, confirmed bonus delivered and remaining bonus reserve.
- Confirmed payments and token deliveries.
- Treasury and liquidity wallet balances where publication is approved.
- Transaction hashes linking to the correct explorer.
- Clear distinction between gross receipts, available cash, refunds owed, expenses and liquidity capital.

Never represent gross sale receipts as free project capital.

## 4. Payment and sale activation gates

No payment widget, payment address, checkout or public sale button may be activated until every applicable gate is completed:

1. Written Turkish legal opinion covering token classification, offer/distribution, marketing, bonus campaign, payment flow, consumer obligations, privacy, tax and any required authorization or licensed intermediary.
2. Final Mainnet token source frozen, reproducibly built, independently reviewed/audited and deployed only after explicit owner approval.
3. Six Mainnet allocation wallets independently verified for address, ownership, role and custody.
4. Sale and bonus allocation formally approved, funded and reconciled against the fixed supply.
5. Backend threat model, penetration/security review, access controls, monitoring, backups and incident response tested.
6. Payment asset, receiving structure, custody, reconciliation, refunds and accounting process approved by counsel and relevant providers.
7. Sale terms, risk disclosures, privacy notice and support process published.
8. End-to-end test completed on testnet, including wrong network, underpayment, overpayment, duplicate payment, failed delivery, refund and service outage.
9. Explicit written project-owner approval to activate the live sale.

## 5. Liquidity is a separate budget

- The 22,500,000 MAVR Liquidity & Market Operations allocation is a token allocation, not the TRX/USDT capital needed for a pool.
- A MAVR/TRX pool requires both MAVR and TRX; the initial deposit ratio determines the starting pool price.
- A MAVR/USDT route requires an actual supported USDT asset and paired reserve.
- Do not promise that the DEX opening price will equal the sale price or that it will remain stable.
- Do not use thin liquidity, wash trading, self-trading or fabricated volume.
- Decide initial pool size only after real capital, risk tolerance, operating reserves and legal path are known.
- Keep sale proceeds, operating reserves and liquidity capital separately accounted for.

## 6. Development sequence

1. **Foundation (current):** document the proposed model, data fields, states, security controls and legal gates. Keep the live homepage unchanged.
2. **Read-only prototype:** public sale information preview with all sale actions disabled and clear pre-launch disclosures.
3. **Backend test environment:** order ledger, admin audit log and testnet payment/delivery simulation; no real funds.
4. **Independent review:** legal, security, wallet custody, accounting and operational review.
5. **Mainnet preparation:** only after written approvals and explicit owner authorization.
6. **Controlled activation:** only after all gates pass; publish actual verified contract, wallet and transaction information.

## 7. Explicitly out of scope until separately approved

- Mainnet deployment or token migration.
- Public token sale or fundraising.
- Collecting USDT, TRX or any other payment.
- Token approvals, transfers, burns or liquidity deposits.
- Automatic bonus promises or yield/return claims.
- Exchange listing claims.
- Any use of private keys, seed phrases or custodial wallet secrets.

## 8. Owner decisions still required

- Whether the 0.055 USDT displayed price and 10% bonus are approved only as planning assumptions or later become legally cleared sale terms.
- Final sale dates, buyer limits, eligibility and refund conditions.
- Final Mainnet wallet addresses and custody arrangements.
- Payment asset and lawful receiving arrangement.
- Initial liquidity budget and pool type.
- Who may approve backend configuration, token delivery and refunds.

**Public status statement:** MAVR is not currently available for purchase. The figures in this document are planning assumptions only. No public sale, payment collection, Mainnet token or DEX market is live.
