# Core Ideas

1. **Money Core is the single source of truth**: Separate "money infrastructure" (Ledger & Risk) from rails/partners. Rails are implementation details — switching partners must never break the core.

2. **Hybrid architecture is mandatory**: Most banks aren't ready to be a modern BaaS (legacy core banking). You must build your own middleware/banking wrapper to translate between modern protocols and legacy systems, controlling latency, retries, and recon.

3. **Bank-grade ledger before features**: Three non-negotiable principles — double-entry ledger, idempotency keys, immutable journal + reconciliation. You need your own sub-ledger for two-way reconciliation against the bank's omnibus account.

4. **Spend first, Credit later**: Spend creates transaction rhythm → generates data → data feeds Credit. Building credit before having behavioral data is a common mistake. You need a "whole-portfolio view" from a clean Spend pipeline before underwriting.

5. **Money flow = pending → available → settled → reconciled**: Never "increase balance immediately." Top-up records pending, Spend records authorization hold, Settlement converts holds to settled or reversal, Recon is mandatory against processor/bank/on-chain.

6. **Decouple reliability from partners**: Multi-provider + circuit breaker + graceful degradation + operational playbooks. A Neobank is a service supply chain — critical paths must have fallbacks.

7. **Compliance is a system, not a checklist**: Four layers end-to-end — Identity (KYC/KYB), Policy (rules engine), Monitoring (transaction monitoring), Reporting (SAR/STR + audit trail). At scale, compliance is the "rate limiter" of revenue.

8. **Integration > Invention**: Use proven building blocks (custody, card rails, KYT), but system discipline (wrapper, sub-ledger, recon, operations) can't be bought — it must be built.

9. **Observability so the system "tells its own story"**: Transaction lifecycle metrics, partner API health, ledger invariants, recon mismatch counts. Without observability, scaling is just gambling.
