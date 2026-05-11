-- ============================================================
-- MediBudget — Complete Supabase Database Schema
-- Production-grade PostgreSQL with RLS, indexes, triggers
-- ============================================================

-- Enable required extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";
CREATE EXTENSION IF NOT EXISTS "postgis";  -- for geospatial hospital queries

-- ============================================================
-- 1. USERS TABLE
-- ============================================================
CREATE TABLE public.users (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  email TEXT UNIQUE NOT NULL,
  full_name TEXT NOT NULL,
  phone TEXT,
  date_of_birth DATE,
  gender TEXT CHECK (gender IN ('male', 'female', 'other', 'prefer_not_to_say')),
  blood_group TEXT,
  avatar_url TEXT,
  locality TEXT,
  state TEXT,
  pincode TEXT,
  language TEXT DEFAULT 'en',
  theme_mode TEXT DEFAULT 'system' CHECK (theme_mode IN ('light', 'dark', 'system')),
  notification_enabled BOOLEAN DEFAULT true,
  biometric_enabled BOOLEAN DEFAULT false,
  mfa_enabled BOOLEAN DEFAULT false,
  is_active BOOLEAN DEFAULT true,
  last_login_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_users_email ON public.users(email);
CREATE INDEX idx_users_locality ON public.users(locality);

-- ============================================================
-- 2. SYMPTOM REPORTS TABLE
-- ============================================================
CREATE TABLE public.symptom_reports (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  symptoms JSONB NOT NULL DEFAULT '[]',       -- array of symptom objects
  severity TEXT CHECK (severity IN ('mild', 'moderate', 'severe', 'emergency')),
  body_area TEXT,
  duration TEXT,
  additional_notes TEXT,
  is_emergency BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_symptom_reports_user ON public.symptom_reports(user_id);
CREATE INDEX idx_symptom_reports_severity ON public.symptom_reports(severity);

-- ============================================================
-- 3. CHATBOT CONVERSATIONS TABLE
-- ============================================================
CREATE TABLE public.chatbot_conversations (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  symptom_report_id UUID REFERENCES public.symptom_reports(id) ON DELETE SET NULL,
  messages JSONB NOT NULL DEFAULT '[]',       -- array of {role, content, timestamp}
  status TEXT DEFAULT 'active' CHECK (status IN ('active', 'completed', 'escalated')),
  summary TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_chatbot_conversations_user ON public.chatbot_conversations(user_id);

-- ============================================================
-- 4. PREDICTED CONDITIONS TABLE
-- ============================================================
CREATE TABLE public.predicted_conditions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  symptom_report_id UUID NOT NULL REFERENCES public.symptom_reports(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  condition_name TEXT NOT NULL,
  probability DECIMAL(5,2),
  severity TEXT CHECK (severity IN ('low', 'moderate', 'high', 'critical')),
  description TEXT,
  recommended_specialist TEXT,
  recommended_tests JSONB DEFAULT '[]',
  urgency_level INTEGER DEFAULT 1 CHECK (urgency_level BETWEEN 1 AND 5),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_predicted_conditions_user ON public.predicted_conditions(user_id);
CREATE INDEX idx_predicted_conditions_report ON public.predicted_conditions(symptom_report_id);

-- ============================================================
-- 5. HOSPITALS TABLE
-- ============================================================
CREATE TABLE public.hospitals (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  type TEXT NOT NULL CHECK (type IN ('government', 'private', 'semi_private', 'clinic', 'specialty')),
  address TEXT,
  city TEXT,
  state TEXT,
  pincode TEXT,
  latitude DECIMAL(10, 8),
  longitude DECIMAL(11, 8),
  phone TEXT,
  email TEXT,
  website TEXT,
  rating DECIMAL(2, 1) DEFAULT 0.0,
  total_reviews INTEGER DEFAULT 0,
  specialties JSONB DEFAULT '[]',
  facilities JSONB DEFAULT '[]',
  is_emergency_available BOOLEAN DEFAULT false,
  ambulance_available BOOLEAN DEFAULT false,
  consultation_fee_range JSONB DEFAULT '{}',   -- {min, max}
  operating_hours JSONB DEFAULT '{}',
  image_url TEXT,
  is_verified BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_hospitals_type ON public.hospitals(type);
CREATE INDEX idx_hospitals_city ON public.hospitals(city);
CREATE INDEX idx_hospitals_location ON public.hospitals(latitude, longitude);

-- ============================================================
-- 6. MEDICINES TABLE
-- ============================================================
CREATE TABLE public.medicines (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  brand_name TEXT NOT NULL,
  generic_name TEXT NOT NULL,
  composition TEXT,
  category TEXT,
  dosage TEXT,              -- e.g. "500mg", "10ml"
  dosage_form TEXT,         -- tablet, capsule, syrup, etc.
  usage TEXT,
  side_effects JSONB DEFAULT '[]',
  warnings JSONB DEFAULT '[]',
  prescription_required BOOLEAN DEFAULT false,
  manufacturer TEXT,
  price DECIMAL(10, 2),
  barcode TEXT,
  image_url TEXT,
  alternatives JSONB DEFAULT '[]',   -- list of related medicine IDs or names
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_medicines_brand ON public.medicines(brand_name);
CREATE INDEX idx_medicines_generic ON public.medicines(generic_name);
CREATE INDEX idx_medicines_barcode ON public.medicines(barcode);

-- ============================================================
-- 6.1 MEDICINE ALIASES TABLE
-- ============================================================
CREATE TABLE public.medicine_aliases (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  medicine_id UUID NOT NULL REFERENCES public.medicines(id) ON DELETE CASCADE,
  alias_name TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_medicine_aliases_name ON public.medicine_aliases(alias_name);
CREATE INDEX idx_medicine_aliases_medicine ON public.medicine_aliases(medicine_id);

-- ============================================================
-- 7. INSURANCE PROVIDERS TABLE
-- ============================================================
CREATE TABLE public.insurance_providers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  logo_url TEXT,
  type TEXT CHECK (type IN ('government', 'private', 'employer')),
  coverage_types JSONB DEFAULT '[]',    -- outpatient, inpatient, surgery, etc.
  max_coverage_amount DECIMAL(12, 2),
  copay_percentage DECIMAL(5, 2) DEFAULT 0,
  deductible DECIMAL(10, 2) DEFAULT 0,
  network_hospitals JSONB DEFAULT '[]',   -- hospital IDs in network
  exclusions JSONB DEFAULT '[]',
  claim_process TEXT,
  contact_phone TEXT,
  contact_email TEXT,
  website TEXT,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_insurance_providers_type ON public.insurance_providers(type);

-- ============================================================
-- 8. USER INSURANCE TABLE (user's linked insurance)
-- ============================================================
CREATE TABLE public.user_insurance (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  insurance_provider_id UUID NOT NULL REFERENCES public.insurance_providers(id),
  policy_number TEXT,
  coverage_amount DECIMAL(12, 2),
  copay_percentage DECIMAL(5, 2) DEFAULT 20,
  deductible DECIMAL(10, 2) DEFAULT 0,
  valid_from DATE,
  valid_until DATE,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_user_insurance_user ON public.user_insurance(user_id);

-- ============================================================
-- 9. GOVERNMENT SCHEMES TABLE
-- ============================================================
CREATE TABLE public.government_schemes (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  short_name TEXT,                 -- e.g. "PMJAY", "CGHS", "ESI"
  description TEXT,
  scheme_type TEXT CHECK (scheme_type IN ('central', 'state', 'district')),
  state TEXT,                      -- NULL means all-India scheme
  coverage_amount DECIMAL(12, 2),
  income_limit DECIMAL(12, 2),     -- annual income ceiling for eligibility
  age_min INTEGER,
  age_max INTEGER,
  gender_restriction TEXT,         -- NULL = no restriction
  bpl_required BOOLEAN DEFAULT false,
  ration_card_types JSONB DEFAULT '[]',  -- ['BPL', 'AAY', 'PHH']
  covered_conditions JSONB DEFAULT '[]',
  covered_procedures JSONB DEFAULT '[]',
  required_documents JSONB DEFAULT '[]',
  application_url TEXT,
  helpline TEXT,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_govt_schemes_state ON public.government_schemes(state);
CREATE INDEX idx_govt_schemes_type ON public.government_schemes(scheme_type);
CREATE INDEX idx_govt_schemes_income ON public.government_schemes(income_limit);

-- ============================================================
-- 10. SCHEME ELIGIBILITY CHECKS (user's eligibility results)
-- ============================================================
CREATE TABLE public.scheme_eligibility (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  scheme_id UUID NOT NULL REFERENCES public.government_schemes(id),
  is_eligible BOOLEAN DEFAULT false,
  eligibility_score DECIMAL(5, 2),  -- percentage match
  reason TEXT,                       -- why eligible / not eligible
  annual_income DECIMAL(12, 2),
  family_size INTEGER,
  has_bpl_card BOOLEAN DEFAULT false,
  ration_card_type TEXT,
  checked_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_scheme_eligibility_user ON public.scheme_eligibility(user_id);

-- ============================================================
-- 11. COST ESTIMATIONS TABLE
-- ============================================================
CREATE TABLE public.cost_estimations (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  symptom_report_id UUID REFERENCES public.symptom_reports(id),
  condition_name TEXT NOT NULL,
  hospital_type TEXT,
  locality TEXT,
  state TEXT,

  -- Cost breakdown
  consultation_fee DECIMAL(10, 2) DEFAULT 0,
  diagnostic_tests_cost DECIMAL(10, 2) DEFAULT 0,
  medicine_cost DECIMAL(10, 2) DEFAULT 0,
  procedure_cost DECIMAL(10, 2) DEFAULT 0,
  hospitalization_cost DECIMAL(10, 2) DEFAULT 0,
  miscellaneous_cost DECIMAL(10, 2) DEFAULT 0,
  total_estimated_cost DECIMAL(12, 2) DEFAULT 0,

  -- Insurance & scheme deductions
  insurance_coverage DECIMAL(10, 2) DEFAULT 0,
  scheme_coverage DECIMAL(10, 2) DEFAULT 0,
  final_payable DECIMAL(12, 2) DEFAULT 0,

  -- Metadata
  hospital_id UUID REFERENCES public.hospitals(id),
  insurance_id UUID REFERENCES public.user_insurance(id),
  scheme_id UUID REFERENCES public.government_schemes(id),
  cost_breakdown JSONB DEFAULT '{}',   -- detailed breakdown JSON
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_cost_estimations_user ON public.cost_estimations(user_id);
CREATE INDEX idx_cost_estimations_condition ON public.cost_estimations(condition_name);

-- ============================================================
-- 12. NOTIFICATIONS TABLE
-- ============================================================
CREATE TABLE public.notifications (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  body TEXT,
  type TEXT CHECK (type IN ('medicine_reminder', 'checkup_reminder', 'emergency', 'scheme_update', 'general')),
  data JSONB DEFAULT '{}',
  is_read BOOLEAN DEFAULT false,
  scheduled_at TIMESTAMPTZ,
  sent_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_notifications_user ON public.notifications(user_id);
CREATE INDEX idx_notifications_type ON public.notifications(type);

-- ============================================================
-- 13. REPORTS TABLE
-- ============================================================
CREATE TABLE public.reports (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  report_type TEXT CHECK (report_type IN ('symptom', 'cost', 'insurance', 'full_health')),
  title TEXT NOT NULL,
  content JSONB DEFAULT '{}',
  file_url TEXT,               -- PDF storage URL
  shared_with JSONB DEFAULT '[]',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_reports_user ON public.reports(user_id);
CREATE INDEX idx_reports_type ON public.reports(report_type);

-- ============================================================
-- 14. EMERGENCY LOGS TABLE
-- ============================================================
CREATE TABLE public.emergency_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  symptom_report_id UUID REFERENCES public.symptom_reports(id),
  severity TEXT NOT NULL,
  location_lat DECIMAL(10, 8),
  location_lng DECIMAL(11, 8),
  nearest_hospital_id UUID REFERENCES public.hospitals(id),
  action_taken TEXT,
  ambulance_called BOOLEAN DEFAULT false,
  resolved BOOLEAN DEFAULT false,
  resolved_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_emergency_logs_user ON public.emergency_logs(user_id);

-- ============================================================
-- 15. ADMIN / AUDIT LOGS TABLE
-- ============================================================
CREATE TABLE public.admin_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES public.users(id),
  action TEXT NOT NULL,
  entity_type TEXT,
  entity_id UUID,
  details JSONB DEFAULT '{}',
  ip_address TEXT,
  user_agent TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_admin_logs_user ON public.admin_logs(user_id);
CREATE INDEX idx_admin_logs_action ON public.admin_logs(action);
CREATE INDEX idx_admin_logs_created ON public.admin_logs(created_at);

-- ============================================================
-- 16. MEDICINE REMINDERS TABLE
-- ============================================================
CREATE TABLE public.medicine_reminders (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  medicine_name TEXT NOT NULL,
  dosage TEXT,
  frequency TEXT CHECK (frequency IN ('once_daily', 'twice_daily', 'thrice_daily', 'weekly', 'custom')),
  times JSONB DEFAULT '[]',  -- ["08:00", "20:00"]
  start_date DATE NOT NULL,
  end_date DATE,
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_medicine_reminders_user ON public.medicine_reminders(user_id);

-- ============================================================
-- 17. FEEDBACK TABLE
-- ============================================================
CREATE TABLE public.feedback (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  category TEXT CHECK (category IN ('bug', 'feature', 'complaint', 'praise', 'other')),
  subject TEXT,
  message TEXT NOT NULL,
  rating INTEGER CHECK (rating BETWEEN 1 AND 5),
  status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'reviewed', 'resolved')),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- 18. USER NOTIFICATION SETTINGS TABLE
-- ============================================================
CREATE TABLE public.user_notifications (
  user_id UUID PRIMARY KEY REFERENCES public.users(id) ON DELETE CASCADE,
  medicine_reminder BOOLEAN DEFAULT true,
  checkup_reminder BOOLEAN DEFAULT true,
  emergency_alerts BOOLEAN DEFAULT true,
  scheme_updates BOOLEAN DEFAULT true,
  promotional BOOLEAN DEFAULT false,
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- 19. SUPPORT MESSAGES TABLE
-- ============================================================
CREATE TABLE public.support_messages (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  subject TEXT NOT NULL,
  message TEXT NOT NULL,
  status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'in_progress', 'resolved')),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================================
-- AUTO-UPDATE TIMESTAMP TRIGGER
-- ============================================================
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ============================================================
-- ACCOUNT DELETION CLEANUP FUNCTION
-- ============================================================
CREATE OR REPLACE FUNCTION delete_user_data()
RETURNS void AS $$
BEGIN
    DELETE FROM public.users WHERE id = auth.uid();
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Apply trigger to tables with updated_at
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON public.users
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_symptom_reports_updated_at BEFORE UPDATE ON public.symptom_reports
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_chatbot_updated_at BEFORE UPDATE ON public.chatbot_conversations
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_hospitals_updated_at BEFORE UPDATE ON public.hospitals
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_medicines_updated_at BEFORE UPDATE ON public.medicines
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_insurance_providers_updated_at BEFORE UPDATE ON public.insurance_providers
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_govt_schemes_updated_at BEFORE UPDATE ON public.government_schemes
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ============================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- ============================================================

-- Enable RLS on all user-owned tables
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.symptom_reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.chatbot_conversations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.predicted_conditions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cost_estimations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.emergency_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_insurance ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.scheme_eligibility ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.medicine_reminders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.feedback ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.support_messages ENABLE ROW LEVEL SECURITY;

-- Users can only read/update/insert their own profile
CREATE POLICY "Users can view own profile" ON public.users
  FOR SELECT USING (auth.uid() = id);
CREATE POLICY "Users can update own profile" ON public.users
  FOR UPDATE USING (auth.uid() = id);
CREATE POLICY "Users can insert own profile" ON public.users
  FOR INSERT WITH CHECK (auth.uid() = id);

-- User Notification Settings RLS
CREATE POLICY "Users can view own notification settings" ON public.user_notifications
  FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can manage own notification settings" ON public.user_notifications
  FOR ALL USING (auth.uid() = user_id);

-- Support Messages RLS
CREATE POLICY "Users can view own support messages" ON public.support_messages
  FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own support messages" ON public.support_messages
  FOR INSERT WITH CHECK (auth.uid() = user_id);

-- User-scoped SELECT policies (own data only)
CREATE POLICY "Users can view own symptom reports" ON public.symptom_reports
  FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own symptom reports" ON public.symptom_reports
  FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can view own conversations" ON public.chatbot_conversations
  FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own conversations" ON public.chatbot_conversations
  FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can view own predictions" ON public.predicted_conditions
  FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own predictions" ON public.predicted_conditions
  FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can view own cost estimations" ON public.cost_estimations
  FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own cost estimations" ON public.cost_estimations
  FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can view own notifications" ON public.notifications
  FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can update own notifications" ON public.notifications
  FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Users can view own reports" ON public.reports
  FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own reports" ON public.reports
  FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can view own emergency logs" ON public.emergency_logs
  FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own emergency logs" ON public.emergency_logs
  FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can view own insurance" ON public.user_insurance
  FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can manage own insurance" ON public.user_insurance
  FOR ALL USING (auth.uid() = user_id);

CREATE POLICY "Users can view own scheme eligibility" ON public.scheme_eligibility
  FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own scheme eligibility" ON public.scheme_eligibility
  FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can view own medicine reminders" ON public.medicine_reminders
  FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can manage own reminders" ON public.medicine_reminders
  FOR ALL USING (auth.uid() = user_id);

CREATE POLICY "Users can view own feedback" ON public.feedback
  FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can submit feedback" ON public.feedback
  FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Public read access for reference data
ALTER TABLE public.hospitals ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Anyone can view hospitals" ON public.hospitals
  FOR SELECT USING (true);

ALTER TABLE public.medicines ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Anyone can view medicines" ON public.medicines
  FOR SELECT USING (true);

ALTER TABLE public.insurance_providers ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Anyone can view insurance providers" ON public.insurance_providers
  FOR SELECT USING (true);

ALTER TABLE public.government_schemes ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Anyone can view government schemes" ON public.government_schemes
  FOR SELECT USING (true);

-- ============================================================
-- SEED DATA: Government Schemes (India)
-- ============================================================
INSERT INTO public.government_schemes (name, short_name, description, scheme_type, state, coverage_amount, income_limit, bpl_required, covered_conditions, required_documents, application_url, helpline) VALUES
('Ayushman Bharat - Pradhan Mantri Jan Arogya Yojana', 'PMJAY', 'Provides health insurance coverage of ₹5 lakh per family per year for secondary and tertiary care hospitalization.', 'central', NULL, 500000, 300000, true, '["cardiac surgery", "knee replacement", "cancer treatment", "dialysis", "organ transplant"]', '["Aadhaar card", "Ration card", "Income certificate"]', 'https://pmjay.gov.in', '14555'),
('Central Government Health Scheme', 'CGHS', 'Comprehensive healthcare for central government employees and pensioners covering OPD and hospitalization.', 'central', NULL, 1000000, NULL, false, '["all treatments", "OPD", "hospitalization", "surgery"]', '["CGHS card", "Government ID", "Service record"]', 'https://cghs.gov.in', '1800-11-3839'),
('Employees State Insurance', 'ESI', 'Medical, cash, maternity, disability and dependent benefits for employees in organized sector earning up to ₹21,000/month.', 'central', NULL, 300000, 252000, false, '["maternity", "disability", "general treatment", "surgery"]', '["ESI card", "Employer certificate", "Aadhaar"]', 'https://esic.nic.in', '1800-11-2526'),
('Rashtriya Swasthya Bima Yojana', 'RSBY', 'Health insurance scheme for BPL families providing coverage of ₹30,000 per family per annum.', 'central', NULL, 30000, 120000, true, '["hospitalization", "day care surgery"]', '["BPL card", "Aadhaar", "Smart card"]', 'https://rsby.gov.in', '1800-11-0026'),
('Aam Aadmi Bima Yojana', 'AABY', 'Insurance for rural landless households providing death and disability cover.', 'central', NULL, 75000, 100000, true, '["accidental death", "permanent disability"]', '["BPL card", "Aadhaar", "Gram Panchayat certificate"]', NULL, NULL),
('Janani Suraksha Yojana', 'JSY', 'Safe motherhood intervention promoting institutional delivery among pregnant women from BPL families.', 'central', NULL, 10000, 150000, true, '["institutional delivery", "prenatal care", "postnatal care"]', '["BPL card", "Aadhaar", "MCP card"]', 'https://nhm.gov.in', '104'),
('Pradhan Mantri Suraksha Bima Yojana', 'PMSBY', 'Accident insurance scheme offering coverage for death or disability due to accident at ₹20/year premium.', 'central', NULL, 200000, NULL, false, '["accidental death", "permanent total disability", "partial disability"]', '["Aadhaar", "Bank account", "Age 18-70"]', 'https://jansuraksha.gov.in', '1800-180-1111'),
('Mahatma Jyotirao Phule Jan Arogya Yojana', 'MJPJAY', 'Maharashtra state health insurance scheme covering ₹1.5 lakh per family for 971 surgeries.', 'state', 'Maharashtra', 150000, 100000, true, '["surgery", "hospitalization", "transplant"]', '["Yellow/Orange ration card", "Aadhaar", "Income certificate"]', 'https://jeevandayee.gov.in', '155388'),
('Arogyasri Health Insurance', 'Arogyasri', 'Telangana/AP state scheme providing ₹5 lakh coverage for BPL families for listed surgeries.', 'state', 'Telangana', 500000, 150000, true, '["cardiac surgery", "cancer", "neurosurgery", "burns", "renal"]', '["White ration card", "Aadhaar", "Income certificate"]', 'https://arogyasri.telangana.gov.in', '104'),
('Chief Minister Comprehensive Health Insurance', 'CMCHIS', 'Tamil Nadu state health insurance scheme providing ₹5 lakh per family for listed procedures.', 'state', 'Tamil Nadu', 500000, 72000, false, '["surgery", "hospitalization", "transplant", "cancer"]', '["Aadhaar", "Family card", "Income certificate"]', 'https://cmchistn.com', '104');

-- ============================================================
-- 20. MEDICINE SCAN LOGS TABLE (Security Audit Trail)
-- ============================================================
CREATE TABLE public.medicine_scan_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES public.users(id) ON DELETE SET NULL,
  scan_mode TEXT CHECK (scan_mode IN ('front', 'back', 'barcode')),
  medicine_name TEXT,
  confidence TEXT CHECK (confidence IN ('high', 'medium', 'low')),
  is_medicine BOOLEAN DEFAULT false,
  raw_text TEXT,   -- truncated to 500 chars in edge function
  error TEXT,
  ip_address TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX idx_medicine_scan_logs_user ON public.medicine_scan_logs(user_id);
CREATE INDEX idx_medicine_scan_logs_created ON public.medicine_scan_logs(created_at);

-- RLS: users can only view their own scan logs
ALTER TABLE public.medicine_scan_logs ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view own scan logs" ON public.medicine_scan_logs
  FOR SELECT USING (auth.uid() = user_id);
-- Edge function (service role) handles inserts — no user INSERT policy needed

-- ============================================================
-- Upgrade medicines table for new AI-enriched fields
-- (Only run if columns don't already exist)
-- ============================================================
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_name = 'medicines' AND column_name = 'name'
  ) THEN
    ALTER TABLE public.medicines ADD COLUMN name TEXT GENERATED ALWAYS AS (brand_name) STORED;
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_name = 'medicines' AND column_name = 'price_per_strip'
  ) THEN
    ALTER TABLE public.medicines ADD COLUMN price_per_strip DECIMAL(10, 2);
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_name = 'medicines' AND column_name = 'tablets_per_strip'
  ) THEN
    ALTER TABLE public.medicines ADD COLUMN tablets_per_strip INTEGER DEFAULT 10;
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_name = 'medicines' AND column_name = 'uses'
  ) THEN
    ALTER TABLE public.medicines ADD COLUMN uses JSONB DEFAULT '[]';
  END IF;
END $$;

-- ============================================================
-- END OF SCHEMA
-- ============================================================
