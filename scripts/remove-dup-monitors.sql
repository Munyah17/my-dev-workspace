-- Remove duplicate/test-deploy monitors from the workspace.
-- Run once in the Supabase SQL Editor. Safe to re-run.
BEGIN;
DELETE FROM workspace_private.monitors WHERE project_id IN (
  'tinaye-wayne-comedy-wjhd','jc-bot-qr6t','zee-pay-gateway-g98f',
  'wi-fi-hotspot-systemv2-1','v0-ppi-trucks-clone-1l',
  'imsv3','tariqifyims-motions','enpasent-im-sv2-3-1','enpassentims-website');
DELETE FROM workspace_private.monitor_environments WHERE project_id IN (
  'tinaye-wayne-comedy-wjhd','jc-bot-qr6t','zee-pay-gateway-g98f',
  'wi-fi-hotspot-systemv2-1','v0-ppi-trucks-clone-1l',
  'imsv3','tariqifyims-motions','enpasent-im-sv2-3-1','enpassentims-website');
DELETE FROM workspace_private.projects WHERE id IN (
  'tinaye-wayne-comedy-wjhd','jc-bot-qr6t','zee-pay-gateway-g98f',
  'wi-fi-hotspot-systemv2-1','v0-ppi-trucks-clone-1l',
  'imsv3','tariqifyims-motions','enpasent-im-sv2-3-1','enpassentims-website');
COMMIT;
