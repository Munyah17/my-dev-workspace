ALTER TABLE developer_connections DROP CONSTRAINT IF EXISTS developer_connections_provider_check;
ALTER TABLE developer_connections ADD CONSTRAINT developer_connections_provider_check
  CHECK(provider IN ('Devin','Cursor','Claude','Codex','ChatGPT','Vercel','Supabase','Cloudflare','Firebase','Netlify'));
ALTER TABLE developer_connections ADD COLUMN IF NOT EXISTS verified_details jsonb;
ALTER TABLE developer_model_runs ADD COLUMN IF NOT EXISTS provider text NOT NULL DEFAULT 'Claude'
  CHECK(provider IN ('Claude','Codex','ChatGPT'));
ALTER TABLE developer_work_links DROP CONSTRAINT IF EXISTS developer_work_links_provider_check;
ALTER TABLE developer_work_links ADD CONSTRAINT developer_work_links_provider_check
  CHECK(provider IN ('Devin','Cursor','Claude','Codex','ChatGPT'));
