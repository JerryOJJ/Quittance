-- Persistent anchor metadata and event indexer state moved from
-- PostgresStorage.ensureSchema() into the versioned migrations.
ALTER TABLE invoices ADD COLUMN IF NOT EXISTS anchor_ledger_key TEXT;
ALTER TABLE invoices ADD COLUMN IF NOT EXISTS anchor_live_until_ledger BIGINT;
ALTER TABLE invoices ADD COLUMN IF NOT EXISTS anchor_expires_at TIMESTAMP;

-- Contract event cursor (issue #1232).
CREATE TABLE IF NOT EXISTS event_cursors (
  contract_id TEXT PRIMARY KEY,
  last_ledger BIGINT NOT NULL,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Anchor mismatch findings: an `anchored` event whose digest differs from the
-- backend's canonical digest is recorded here and never written to the invoice.
CREATE TABLE IF NOT EXISTS anchor_mismatch_findings (
  id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  invoice_id TEXT NOT NULL,
  seller_public_key TEXT NOT NULL,
  claimed_digest VARCHAR(64) NOT NULL,
  expected_digest VARCHAR(64),
  tx_hash VARCHAR(64) NOT NULL,
  ledger BIGINT NOT NULL,
  contract_id TEXT NOT NULL,
  detected_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (contract_id, tx_hash, invoice_id, claimed_digest)
);
CREATE INDEX IF NOT EXISTS idx_anchor_mismatch_findings_invoice
  ON anchor_mismatch_findings(invoice_id, detected_at);
