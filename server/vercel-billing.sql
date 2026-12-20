-- Clean up tables a public-schema run may have created by mistake.
DROP TABLE IF EXISTS public.platform_billing_event_reads, public.platform_billing_events, public.platform_billing_samples;

CREATE TABLE IF NOT EXISTS workspace_private.platform_billing_samples (
  team text NOT NULL, sampled_on date NOT NULL, service text NOT NULL,
  cost_usd numeric NOT NULL, PRIMARY KEY(team, sampled_on, service)
);
CREATE TABLE IF NOT EXISTS workspace_private.platform_billing_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(), kind text NOT NULL CHECK(kind IN ('spend_warning','spend_recovered')),
  detail jsonb NOT NULL, created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS workspace_private.platform_billing_event_reads (
  account_id text REFERENCES workspace_private.accounts, event_id uuid REFERENCES workspace_private.platform_billing_events,
  PRIMARY KEY(account_id,event_id)
);

-- Billing period runs 5th -> 5th of each month; owner target is $19 by month end.
CREATE OR REPLACE FUNCTION workspace_private.platform_billing_summary() RETURNS jsonb
LANGUAGE sql STABLE SECURITY DEFINER SET search_path=workspace_private,pg_temp AS $$
  WITH bounds AS (
    SELECT CASE WHEN current_date >= date_trunc('month',current_date)+interval '4 days'
                THEN date_trunc('month',current_date)+interval '4 days'
                ELSE date_trunc('month',current_date)-interval '1 month'+interval '4 days' END::date AS start,
           CASE WHEN current_date >= date_trunc('month',current_date)+interval '4 days'
                THEN date_trunc('month',current_date)+interval '1 month'+interval '4 days'
                ELSE date_trunc('month',current_date)+interval '4 days' END::date AS "end"
  ), period AS (
    SELECT COALESCE(sum(cost_usd),0) AS spent, count(DISTINCT sampled_on) AS days_seen
    FROM platform_billing_samples s, bounds b
    WHERE s.sampled_on >= b.start AND s.sampled_on < b."end"
  ), by_service AS (
    SELECT jsonb_agg(jsonb_build_object('service',service,'cost',total) ORDER BY total DESC) services FROM (
      SELECT s.service, sum(s.cost_usd) AS total FROM platform_billing_samples s, bounds b
      WHERE s.sampled_on >= b.start AND s.sampled_on < b."end" GROUP BY s.service
    ) ranked
  )
  SELECT jsonb_build_object(
    'periodStart', b.start, 'periodEnd', b."end",
    'daysElapsed', greatest(1, current_date-b.start),
    'daysInPeriod', b."end"-b.start,
    'spent', round(COALESCE(p.spent,0),2),
    'projected', round(COALESCE(p.spent,0) * (b."end"-b.start)::numeric / greatest(1,current_date-b.start),2),
    'target', 19, 'services', COALESCE(s.services,'[]'::jsonb)
  ) FROM bounds b, period p, by_service s
$$;

CREATE OR REPLACE FUNCTION workspace_private.record_billing_samples(team_id text, samples jsonb) RETURNS integer
LANGUAGE sql SECURITY DEFINER SET search_path=workspace_private,pg_temp AS $$
  WITH rows AS (
    SELECT team_id AS team, (x->>'day')::date AS day, x->>'service' AS service, (x->>'cost')::numeric AS cost
    FROM jsonb_array_elements(samples) x
  ), saved AS (
    INSERT INTO platform_billing_samples(team,sampled_on,service,cost_usd)
    SELECT team,day,service,cost FROM rows
    ON CONFLICT (team,sampled_on,service) DO UPDATE SET cost_usd=excluded.cost_usd
    RETURNING 1
  ) SELECT count(*)::integer FROM saved
$$;

CREATE OR REPLACE FUNCTION workspace_private.platform_billing_check(target numeric DEFAULT 19) RETURNS void
LANGUAGE plpgsql SECURITY DEFINER SET search_path=workspace_private,pg_temp AS $$
DECLARE summary jsonb; projected numeric; seen integer;
BEGIN
  summary := platform_billing_summary();
  projected := (summary->>'projected')::numeric;
  SELECT count(*) INTO seen FROM platform_billing_events
    WHERE kind='spend_warning' AND created_at > now()-interval '24 hours';
  IF projected > target AND seen = 0 AND (summary->>'spent')::numeric > 0 THEN
    INSERT INTO platform_billing_events(kind,detail) VALUES('spend_warning',summary);
  END IF;
END $$;

ALTER TABLE workspace_private.platform_billing_samples ENABLE ROW LEVEL SECURITY;
ALTER TABLE workspace_private.platform_billing_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE workspace_private.platform_billing_event_reads ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS billing_samples_read ON workspace_private.platform_billing_samples;
DROP POLICY IF EXISTS billing_samples_read ON workspace_private.platform_billing_samples;
CREATE POLICY billing_samples_read ON workspace_private.platform_billing_samples FOR SELECT TO workspace_app
  USING (workspace_private.actor_workspace() IS NOT NULL);
DROP POLICY IF EXISTS billing_events_read ON workspace_private.platform_billing_events;
DROP POLICY IF EXISTS billing_events_read ON workspace_private.platform_billing_events;
CREATE POLICY billing_events_read ON workspace_private.platform_billing_events FOR SELECT TO workspace_app
  USING (workspace_private.actor_workspace() IS NOT NULL);
DROP POLICY IF EXISTS billing_reads ON workspace_private.platform_billing_event_reads;
DROP POLICY IF EXISTS billing_reads ON workspace_private.platform_billing_event_reads;
CREATE POLICY billing_reads ON workspace_private.platform_billing_event_reads FOR ALL TO workspace_app
  USING (account_id=workspace_private.actor()) WITH CHECK (account_id=workspace_private.actor());
GRANT SELECT ON workspace_private.platform_billing_samples,workspace_private.platform_billing_events TO workspace_app;
GRANT SELECT,INSERT,DELETE ON workspace_private.platform_billing_event_reads TO workspace_app;
REVOKE ALL ON FUNCTION workspace_private.record_billing_samples(text,jsonb),workspace_private.platform_billing_check(numeric),workspace_private.platform_billing_summary() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION workspace_private.record_billing_samples(text,jsonb),workspace_private.platform_billing_check(numeric) TO workspace_monitor_worker;
GRANT EXECUTE ON FUNCTION workspace_private.platform_billing_summary() TO workspace_app;
