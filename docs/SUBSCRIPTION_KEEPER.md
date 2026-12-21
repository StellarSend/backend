# Subscription Keeper Architecture

This document explains how recurring subscription executions are scheduled, triggered, and processed in StellarSend Backend (`src/routes/keeper.rs`).

## Execution Modes

1. **Background Tokio Interval (`src/main.rs`):**
   A periodic background task wakes up on a configured interval and runs a keeper pass over due subscriptions.
2. **On-Demand HTTP Trigger (`POST /api/keeper/run-subscriptions`):**
   Defined in [`src/routes/keeper.rs`](../src/routes/keeper.rs) (`run_subscriptions`), allowing operators or external cron schedulers to trigger a keeper pass manually.

## Keeper Pass Pipeline

When `run_subscriptions` (or the background interval) runs:

1. Instantiates `SubscriptionService` (PostgreSQL pool), `StellarService` (`horizon_url`), `SorobanService` (`soroban_rpc_url`), and `TransactionService` (PostgreSQL pool).
2. Calls `SubscriptionService::run_due_executions(&state.config, &stellar, &soroban, &tx_svc)` to:
   - Query active subscriptions whose `next_run_at` is due.
   - Submit the recurring payment transaction via Horizon / Soroban.
   - Record the transaction outcome and advance `next_run_at` (or mark failed/paused according to retry policy).
3. Returns `{ "success": true, "data": summary }`.

## Security Considerations

`POST /api/keeper/run-subscriptions` does not require user JWT auth (`AuthUser`) so external cron callers can invoke it without user credentials. In production, restrict access to trusted internal networks or place it behind a reverse-proxy IP allowlist / shared-secret header.
