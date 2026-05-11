-- ============================================================
-- MediBudget — Migration: Medicine Scan Logs + DB Enrichment
-- Run this in the Supabase SQL editor for project:
--   azxywnvtmqgecgnwjqjq.supabase.co
-- ============================================================

-- ── 1. Medicine Scan Logs (Security Audit Trail) ──────────────────────────────
CREATE TABLE IF NOT EXISTS public.medicine_scan_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES public.users(id) ON DELETE SET NULL,
  scan_mode TEXT CHECK (scan_mode IN ('front', 'back', 'barcode')),
  medicine_name TEXT,
  confidence TEXT CHECK (confidence IN ('high', 'medium', 'low')),
  is_medicine BOOLEAN DEFAULT false,
  raw_text TEXT,
  error TEXT,
  ip_address TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_medicine_scan_logs_user
  ON public.medicine_scan_logs(user_id);

CREATE INDEX IF NOT EXISTS idx_medicine_scan_logs_created
  ON public.medicine_scan_logs(created_at DESC);

-- RLS
ALTER TABLE public.medicine_scan_logs ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can view own scan logs" ON public.medicine_scan_logs;
CREATE POLICY "Users can view own scan logs" ON public.medicine_scan_logs
  FOR SELECT USING (auth.uid() = user_id);

-- ── 2. Enrich Medicines Table (idempotent) ────────────────────────────────────

-- Add 'name' virtual column aliased to brand_name (for backward compatibility
-- with the search service which queries the 'name' column)
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public'
      AND table_name   = 'medicines'
      AND column_name  = 'name'
  ) THEN
    -- Add a plain text column; populate from brand_name
    ALTER TABLE public.medicines ADD COLUMN name TEXT;
    UPDATE public.medicines SET name = brand_name WHERE name IS NULL;
  END IF;
END $$;

-- price_per_strip
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public'
      AND table_name   = 'medicines'
      AND column_name  = 'price_per_strip'
  ) THEN
    ALTER TABLE public.medicines ADD COLUMN price_per_strip DECIMAL(10, 2);
    UPDATE public.medicines SET price_per_strip = price WHERE price_per_strip IS NULL;
  END IF;
END $$;

-- tablets_per_strip
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public'
      AND table_name   = 'medicines'
      AND column_name  = 'tablets_per_strip'
  ) THEN
    ALTER TABLE public.medicines ADD COLUMN tablets_per_strip INTEGER DEFAULT 10;
  END IF;
END $$;

-- uses (JSON array of use-case strings, from AI)
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public'
      AND table_name   = 'medicines'
      AND column_name  = 'uses'
  ) THEN
    ALTER TABLE public.medicines ADD COLUMN uses JSONB DEFAULT '[]';
  END IF;
END $$;

-- ── 3. Sync name column trigger ───────────────────────────────────────────────
-- Keeps 'name' in sync with 'brand_name' for any future inserts/updates
CREATE OR REPLACE FUNCTION sync_medicine_name()
RETURNS TRIGGER AS $$
BEGIN
  IF NEW.name IS NULL OR NEW.name = '' THEN
    NEW.name = NEW.brand_name;
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_sync_medicine_name ON public.medicines;
CREATE TRIGGER trg_sync_medicine_name
  BEFORE INSERT OR UPDATE ON public.medicines
  FOR EACH ROW EXECUTE FUNCTION sync_medicine_name();

-- ── End of migration ──────────────────────────────────────────────────────────
