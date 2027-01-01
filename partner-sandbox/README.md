# Partner onboarding and verification (V7 sandbox)

The test adapter is server-side JavaScript, not part of the APK. It is not a production endpoint, payment service, signed-off integration, or provider account. The only fixtures in tests are invented. Existing Play & Earn cash balances cannot be changed through this module. No provider logo, fake promotional offer or simulated partnership is shown in the client.

## Suggested provider sequence

1. ayeT-Studios: [publisher portal/offerwall](https://www.ayetstudios.com/products/offerwall), [API](https://www.ayetstudios.com/openapi/publisher-doc), [payment details](https://docs.ayetstudios.com/v/product-docs/dashboard-setup/account/payments-and-billing). Published PayPal minimum $25, confirm our account's terms and permission for cash-out.
2. BitLabs: [publisher API](https://developer.bitlabs.ai/docs/getting-started), [billing](https://developer.bitlabs.ai/docs/payments-billing). $100 minimum, net 30.
3. Torox: [publisher integration](https://torox.io/publisher-integration-guide/), [terms](https://torox.io/terms). $200 minimum, net 30.
4. CPX Research: [publisher application](https://publisher.cpx-research.com/index.php?page=register), [terms](https://cpx-research.com/en/terms.php). Ask specifically about cash-out incentives and eligibility before enabling.

## ayeT fixture configuration

The publisher configures its own exact callback field mapping: callback_type, transaction_id, payout_usd, external_identifier, adslot_id, is_chargeback, optionally event_name. The adapter uses the documented SHA256 HMAC over sorted URL-encoded parameters and checks the exact placement and internal opaque user identifier. The [signature specification](https://docs.ayetstudios.com/v/product-docs/callbacks-and-testing/callback-verification/hmac-security-hash-optional) and [conversion API](https://www.ayetstudios.com/openapi/publisher-doc) are the reference; test real provider-supplied signed examples before activating. Unknown, duplicated, unpaid or improperly signed callback fields fail closed.

The fixture stores signed credits as *held*, uses integer microdollars, calculates 40% under the existing policy (round down to cents), deduplicates using provider plus transaction ID, and handles reversal-before-credit and repeat reversal. Conflicting amounts or users do not alter the ledger. No real funds are issued, even after a signed conversion. No user identity is persisted to disk.

Before production: obtain explicit partner approval and keys stored outside Git, validate allowed traffic and cash rewards, confirm legal/privacy policies and age/geo requirements, configure HTTPS callback with durable transaction-level uniqueness and audit, reconcile provider invoices and charges, implement reserve and cash-out review with account-level fraud flags and payout provider. A verified event is not proof that cleared money has arrived. Release real cash only after reconciliation and eligibility approval. The in-memory fixture is not a production ledger and cannot secure multi-process operation.
