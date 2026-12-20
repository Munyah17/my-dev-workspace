CREATE OR REPLACE FUNCTION platform_monitoring_health() RETURNS text
LANGUAGE sql STABLE SECURITY DEFINER SET search_path=workspace_private,pg_temp AS $$
  SELECT CASE
    WHEN count(*) FILTER (WHERE observed_at > now()-interval '2 minutes')=2 THEN 'healthy'
    WHEN count(*)=0 THEN 'unreported'
    ELSE 'stale'
  END FROM worker_status
$$;
REVOKE ALL ON FUNCTION platform_monitoring_health() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION platform_monitoring_health() TO workspace_gateway;
