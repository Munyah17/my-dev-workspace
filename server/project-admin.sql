CREATE OR REPLACE FUNCTION workspace_private.workspace_owner(workspace text) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER SET search_path=workspace_private,pg_temp AS $$
  SELECT EXISTS(SELECT 1 FROM memberships m WHERE m.account_id=actor() AND m.workspace_id=workspace AND m.role='owner')
$$;
CREATE OR REPLACE FUNCTION workspace_private.actor_workspace() RETURNS text
LANGUAGE sql STABLE SECURITY DEFINER SET search_path=workspace_private,pg_temp AS $$
  SELECT m.workspace_id FROM memberships m WHERE m.account_id=actor() AND m.role='owner' LIMIT 1
$$;
REVOKE ALL ON FUNCTION workspace_private.workspace_owner(text),workspace_private.actor_workspace() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION workspace_private.workspace_owner(text),workspace_private.actor_workspace() TO workspace_app;
DROP POLICY IF EXISTS project_create ON workspace_private.projects;
DROP POLICY IF EXISTS project_create ON workspace_private.projects;
CREATE POLICY project_create ON workspace_private.projects FOR INSERT WITH CHECK (workspace_private.workspace_owner(workspace_id));
GRANT INSERT ON workspace_private.projects TO workspace_app;
ALTER TABLE workspace_private.projects ADD COLUMN IF NOT EXISTS repository text;
