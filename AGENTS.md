# Operating rules

## Hosting budget (owner-set)

Vercel and Supabase hosting allowances are limited. Do not burn requests,
compute, or tokens on retry loops that are not working.

Settings (edit these numbers as budget allows):

| Setting | Value |
| --- | --- |
| `RECOVERY_MAX_ATTEMPTS` | 3 |
| `RECOVERY_MIN_INTERVAL` | 24 hours |
| `MONITOR_INTERVAL_SECONDS` | 300 |
| `SCHEDULED_HEALTH_CRON` | disabled |

- Restarting or fixing a broken app/worker: at most `RECOVERY_MAX_ATTEMPTS`
  tries, spaced at least `RECOVERY_MIN_INTERVAL` apart. After the last
  attempt, stop and report it failed — do not keep retrying.
- No background polling loops for verification; check once, report, and wait
  for a human action or the next interval.
- Scheduled/cron work (health-check crons, polling watchers) stays off unless
  the owner asks. When raising budget, revisit these numbers with the owner.
