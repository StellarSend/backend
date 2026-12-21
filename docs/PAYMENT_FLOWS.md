# Payment Flow Sequence Diagrams

This document illustrates the end-to-end API flows for **Send**, **Batch**, **Subscription**, and **Escrow** operations in StellarSend Backend.

## 1. Single Send Payment Flow

```mermaid
sequenceDiagram
    actor Client
    participant API as StellarSend API (payments.rs)
    participant DB as PostgreSQL
    participant Horizon as Stellar Horizon / Soroban

    Client->>API: POST /api/payments/quote (Bearer JWT)
    API->>Horizon: Fetch exchange rate & fee estimate
    Horizon-->>API: Quote details
    API-->>Client: 200 OK (quote)

    Client->>API: POST /api/payments/send (signed XDR / payload)
    API->>DB: Insert pending payment record
    API->>Horizon: Submit transaction
    Horizon-->>API: Tx hash & ledger result
    API->>DB: Update payment status & tx_hash
    API-->>Client: 200 OK (payment result)
```

## 2. Batch Payment Flow

```mermaid
sequenceDiagram
    actor Client
    participant API as StellarSend API (payments.rs)
    participant DB as PostgreSQL
    participant Horizon as Stellar Horizon

    Client->>API: POST /api/payments/batch (recipients[], asset, Bearer JWT)
    API->>API: Validate recipient list & amounts
    API->>DB: Persist batch & individual items (pending)
    API->>Horizon: Submit batch transaction
    Horizon-->>API: Batch tx hash & result
    API->>DB: Mark batch & items completed/failed
    API-->>Client: 200 OK (batch summary)
```

## 3. Subscription & Keeper Flow

```mermaid
sequenceDiagram
    actor Client
    participant API as Subscriptions API (subscriptions.rs)
    participant Keeper as Keeper Route (keeper.rs)
    participant DB as PostgreSQL
    participant Horizon as Stellar Horizon

    Client->>API: POST /api/subscriptions (plan, interval, Bearer JWT)
    API->>DB: Create active subscription & next_run_at
    API-->>Client: 200 OK (subscription)

    Note over Keeper,DB: Scheduled / triggered execution
    Keeper->>DB: Query due active subscriptions
    Keeper->>Horizon: Execute recurring payment
    Horizon-->>Keeper: Tx hash / status
    Keeper->>DB: Advance next_run_at & log execution

    Client->>API: DELETE /api/subscriptions/:id
    API->>DB: Mark subscription cancelled
    API-->>Client: 200 OK (cancelled)
```

## 4. Escrow Create, Release, and Refund Flow

```mermaid
sequenceDiagram
    actor Client
    participant API as Escrows API (escrows.rs)
    participant DB as PostgreSQL
    participant Soroban as Soroban / Horizon

    Client->>API: POST /api/escrows (Bearer JWT)
    API->>DB: Create escrow record
    API-->>Client: 200 OK (escrow)

    alt Release Escrow
        Client->>API: POST /api/escrows/:id/release/build
        API-->>Client: Unsigned XDR
        Client->>API: POST /api/escrows/:id/release (signed XDR)
        API->>Soroban: Submit release transaction
        Soroban-->>API: Confirmed
        API->>DB: Update escrow status = released
        API-->>Client: 200 OK
    else Refund Escrow
        Client->>API: POST /api/escrows/:id/refund/build
        API-->>Client: Unsigned XDR
        Client->>API: POST /api/escrows/:id/refund (signed XDR)
        API->>Soroban: Submit refund transaction
        Soroban-->>API: Confirmed
        API->>DB: Update escrow status = refunded
        API-->>Client: 200 OK
    end
```
