ALTER TABLE vps_rentals ADD COLUMN IF NOT EXISTS profile text NOT NULL DEFAULT 'nginx'
  CHECK(profile IN ('node','laravel','nginx','php','debian','ubuntu'));

-- Reuse the existing prepaid reservation and rounding rules.
CREATE OR REPLACE FUNCTION vps_reserve_profile(w text, rid uuid, title text, public_key text, duration integer, rate integer, template text)
RETURNS boolean LANGUAGE plpgsql SECURITY DEFINER SET search_path=workspace_private,pg_temp AS $$
DECLARE previous_profile text;
BEGIN
  IF NOT developer_workspace_owner(w) OR template IS NULL
    OR template NOT IN ('node','laravel','nginx','php','debian','ubuntu') THEN RETURN false; END IF;
  PERFORM pg_advisory_xact_lock(hashtext(w),231042011);
  PERFORM pg_advisory_xact_lock(hashtext(rid::text));
  SELECT profile INTO previous_profile FROM vps_rentals WHERE id=rid;
  IF FOUND AND previous_profile<>template THEN RETURN false; END IF;
  IF NOT vps_reserve(w,rid,title,public_key,duration,rate) THEN RETURN false; END IF;
  IF previous_profile IS NULL THEN
    UPDATE vps_rentals SET profile=template WHERE workspace_id=w AND id=rid;
  END IF;
  RETURN true;
END $$;
REVOKE ALL ON FUNCTION vps_reserve_profile(text,uuid,text,text,integer,integer,text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION vps_reserve_profile(text,uuid,text,text,integer,integer,text) TO workspace_app;
