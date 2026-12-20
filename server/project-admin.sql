CREATE OR REPLACE FUNCTION workspace_owner(workspace text) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path=workspace_private,pg_temp AS $$
  SELECT EXISTS(SELECT 1 FROM memberships m WHERE m.account_id=actor() AND m.workspace_id=workspace AND m.role='owner')
$$;
CREATE OR REPLACE FUNCTION actor_workspace() RETURNS text
LANGUAGE sql STABLE SECURITY DEFINER SET search_path=workspace_private,pg_temp AS $$
  SELECT m.workspace_id FROM memberships m WHERE m.account_id=actor() AND m.role='owner' LIMIT 1
$$;
REVOKE ALL ON FUNCTION workspace_owner(text),actor_workspace() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION workspace_owner(text),actor_workspace() TO workspace_app;
DROP POLICY IF EXISTS project_create ON projects;
CREATE POLICY project_create ON projects FOR INSERT WITH CHECK (workspace_owner(workspace_id));
GRANT INSERT ON projects TO workspace_app;
ALTER TABLE projects ADD COLUMN IF NOT EXISTS repository text;
