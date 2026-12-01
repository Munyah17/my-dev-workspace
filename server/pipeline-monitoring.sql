ALTER TABLE monitors ADD COLUMN IF NOT EXISTS pipeline_config jsonb
  CHECK(pipeline_config IS NULL OR kind='availability');
GRANT UPDATE(pipeline_config) ON monitors TO workspace_app;

CREATE OR REPLACE FUNCTION claim_monitor(check_kind text) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path=workspace_private,pg_temp AS $$
DECLARE job uuid; result jsonb;
BEGIN
  -- Pipeline scheduling is separate from plain HTTP availability.
  INSERT INTO check_runs(monitor_id,scheduled_for)
    SELECT id,next_due FROM monitors
    WHERE NOT paused AND ((kind=check_kind AND pipeline_config IS NULL)
      OR (check_kind='pipeline' AND pipeline_config IS NOT NULL)) AND next_due<=clock_timestamp()
    ON CONFLICT DO NOTHING;
  SELECT r.id INTO job FROM check_runs r JOIN monitors m ON m.id=r.monitor_id
    WHERE ((m.kind=check_kind AND m.pipeline_config IS NULL)
      OR (check_kind='pipeline' AND m.pipeline_config IS NOT NULL)) AND NOT m.paused AND
      (r.state='queued' OR (r.state='running' AND r.lease_until<=clock_timestamp()))
    ORDER BY r.manual DESC,r.scheduled_for,r.id LIMIT 1 FOR UPDATE OF r SKIP LOCKED;
  IF job IS NULL THEN RETURN NULL; END IF;
  UPDATE check_attempts SET state='abandoned',finished_at=clock_timestamp() WHERE run_id=job AND state='running';
  UPDATE check_runs SET state='running',lease_token=gen_random_uuid(),
    lease_until=clock_timestamp()+interval '180 seconds',attempts=attempts+1 WHERE id=job;
  INSERT INTO check_attempts(run_id,number) SELECT id,attempts FROM check_runs WHERE id=job;
  SELECT jsonb_build_object('run',r.id,'lease',r.lease_token,'monitor',to_jsonb(m),'workflow',to_jsonb(w),
      'recoveryAfter',(SELECT i.first_failure_at FROM incidents i WHERE i.monitor_id=m.id AND i.recovered_at IS NULL AND m.pipeline_config IS NOT NULL))
    INTO result FROM check_runs r JOIN monitors m ON m.id=r.monitor_id LEFT JOIN workflows w ON w.id=m.workflow_id WHERE r.id=job;
  RETURN result;
END $$;
