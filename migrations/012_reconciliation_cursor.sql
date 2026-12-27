-- Migration 012: Durable cursor checkpoint for batch reconciliation (#179)
--
-- ReconciliationService::reconcile_stuck_transactions previously always
-- selected from the smallest `stellar_tx_hash` (`ORDER BY stellar_tx_hash
-- LIMIT 50`). If a sweep stopped midway (error, panic, or process restart)
-- or encountered unresolved/failing rows near the front of the ordered set,
-- the next sweep restarted from the beginning instead of resuming after the
-- last processed hash — causing duplicate Horizon lookups and risking
-- starvation of later hashes.
--
-- Storing a single-row checkpoint (`id = 1`) lets each sweep resume right
-- after `last_processed_hash` and wrap back to NULL once it reaches the tail
-- of the ordered set so previously unconfirmed/errored rows are retried on
-- the next cycle.

CREATE TABLE IF NOT EXISTS reconciliation_checkpoints (
    id                  SMALLINT    PRIMARY KEY CHECK (id = 1),
    last_processed_hash TEXT,
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

INSERT INTO reconciliation_checkpoints (id, last_processed_hash)
VALUES (1, NULL)
ON CONFLICT (id) DO NOTHING;
