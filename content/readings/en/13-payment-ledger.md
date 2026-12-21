## Double-entry ledger

**A double-entry ledger records each transaction as balanced postings.**

Balance postings separately for each currency. You can materialize a balance from the journal and update it in the same database transaction as the new postings.

**Example.** For a purchase of 100 BYN, signed balances change by −100 for the buyer, +90 for the seller and +10 for the fee account. The entries sum to zero. A full refund gets its own operation key and a new set of reversing entries.

## Reconciliation

**Reconciliation compares independent records to find missing or inconsistent movements.**

Use the same cutoff when comparing journal entries against balances or an external statement. Preserve operation identity across retries.

**Example.** A provider confirms a charge while the local payment still shows pending. Match the ID, currency and amount, then post the confirmed movement once. Repeating reconciliation must leave the balance unchanged.
