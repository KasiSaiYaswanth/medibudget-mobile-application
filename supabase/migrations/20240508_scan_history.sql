-- ============================================================
-- MediBudget — Scan History Table Migration
-- Run in: Supabase Dashboard → SQL Editor
-- ============================================================

CREATE TABLE IF NOT EXISTS public.scan_history (
  id            UUID          DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id       UUID          REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  medicine_name TEXT          NOT NULL,
  generic_name  TEXT,
  confidence    TEXT          CHECK (confidence IN ('high', 'medium', 'low', 'unknown')),
  scan_mode     TEXT          CHECK (scan_mode IN ('front', 'back', 'barcode', 'gallery')),
  is_saved      BOOLEAN       DEFAULT FALSE,
  medicine_data JSONB,        -- Full Medicine JSON for offline re-open
  scanned_at    TIMESTAMPTZ   DEFAULT NOW() NOT NULL
);

-- ── Row Level Security ──────────────────────────────────────
ALTER TABLE public.scan_history ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can read own scan history"
  ON public.scan_history
  FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own scan history"
  ON public.scan_history
  FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own scan history"
  ON public.scan_history
  FOR UPDATE
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete own scan history"
  ON public.scan_history
  FOR DELETE
  USING (auth.uid() = user_id);

-- ── Indexes ──────────────────────────────────────────────────
CREATE INDEX IF NOT EXISTS idx_scan_history_user_scanned
  ON public.scan_history(user_id, scanned_at DESC);

CREATE INDEX IF NOT EXISTS idx_scan_history_saved
  ON public.scan_history(user_id, is_saved)
  WHERE is_saved = TRUE;
