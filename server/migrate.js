import { createHash } from 'node:crypto'
import { readFile } from 'node:fs/promises'
import { pathToFileURL } from 'node:url'
import { openDatabase, scopedTransaction } from './database.js'

// Applies a .sql file whenever its contents change. Each file must be fully
// idempotent: re-running an unchanged schema is a no-op, but an edited file
// re-executes in full so new objects/columns actually land. This replaces the
// old to_regclass sentinels, which silently skipped whole files forever.
// When a file changes, every migration after it in `migrations` is force
// re-applied — later files legitimately rewrite objects from earlier ones
// (e.g. CHECK constraint widening), and an isolated re-apply would regress them.
const migrations = [
  ['./monitoring.sql', 231042002],
  ['./pipeline-monitoring.sql', 231042017],
  ['./platform-health.sql', 231042016],
  ['./project-admin.sql', 231042018],
  ['./vercel-billing.sql', 231042019],
  ['./maintenance.sql', 231042003],
  ['./billing.sql', 231042004],
  ['./billing-editor.sql', 231042009],
  ['./operations.sql', 231042005],
  ['./workspace-tools.sql', 231042006],
  ['./integration-catalog.sql', 231042007],
  ['./integration-credentials.sql', 231042008],
  ['./agency-integrations.sql', 231042010],
  ['./vps.sql', 231042011],
  ['./vps-profiles.sql', 231042015],
  ['./stack-deploy.sql', 231042012],
  ['./grok.sql', 231042013],
]

async function applyFile(tx, file) {
  const source = await readFile(new URL(file, import.meta.url), 'utf8')
  await tx.exec(source)
  await tx.query(`INSERT INTO workspace_private.schema_migrations(name,sha) VALUES($1,$2)
    ON CONFLICT(name) DO UPDATE SET sha=excluded.sha,applied_at=now()`,
    [file, createHash('sha256').update(source).digest('hex')])
}

async function migrateFile(tx, file, lock) {
  await tx.query('SELECT pg_advisory_xact_lock($1)', [lock])
  await tx.exec(`CREATE TABLE IF NOT EXISTS workspace_private.schema_migrations(
    name text PRIMARY KEY, sha text NOT NULL, applied_at timestamptz NOT NULL DEFAULT now())`)
  const source = await readFile(new URL(file, import.meta.url), 'utf8')
  const sha = createHash('sha256').update(source).digest('hex')
  const { rows } = await tx.query('SELECT sha FROM workspace_private.schema_migrations WHERE name=$1', [file])
  if (rows[0]?.sha === sha) return
  await tx.exec(source)
  await tx.query(`INSERT INTO workspace_private.schema_migrations(name,sha) VALUES($1,$2)
    ON CONFLICT(name) DO UPDATE SET sha=excluded.sha,applied_at=now()`, [file, sha])
  const idx = migrations.findIndex(m => m[0] === file)
  for (const [f, l] of migrations.slice(idx + 1)) {
    await tx.query('SELECT pg_advisory_xact_lock($1)', [l])
    await applyFile(tx, f)
  }
}

export const migrateMonitoring = tx => migrateFile(tx, './monitoring.sql', 231042002)
export const migrateMaintenance = tx => migrateFile(tx, './maintenance.sql', 231042003)
export const migrateBilling = tx => migrateFile(tx, './billing.sql', 231042004)
export const migrateOperations = tx => migrateFile(tx, './operations.sql', 231042005)
export const migrateWorkspaceTools = tx => migrateFile(tx, './workspace-tools.sql', 231042006)
export const migrateIntegrationCatalog = tx => migrateFile(tx, './integration-catalog.sql', 231042007)
export const migrateIntegrationCredentials = tx => migrateFile(tx, './integration-credentials.sql', 231042008)
export const migrateBillingEditor = tx => migrateFile(tx, './billing-editor.sql', 231042009)
export const migrateAgencyIntegrations = tx => migrateFile(tx, './agency-integrations.sql', 231042010)
export const migrateVps = tx => migrateFile(tx, './vps.sql', 231042011)
export const migrateStackDeploy = tx => migrateFile(tx, './stack-deploy.sql', 231042012)
export const migrateGrok = tx => migrateFile(tx, './grok.sql', 231042013)
export const migrateVpsProfiles = tx => migrateFile(tx, './vps-profiles.sql', 231042015)
export const migratePlatformHealth = tx => migrateFile(tx, './platform-health.sql', 231042016)
export const migratePipelineMonitoring = tx => migrateFile(tx, './pipeline-monitoring.sql', 231042017)
export const migrateProjectAdmin = tx => migrateFile(tx, './project-admin.sql', 231042018)
export const migrateVercelBilling = tx => migrateFile(tx, './vercel-billing.sql', 231042019)

if (process.argv[1] && pathToFileURL(process.argv[1]).href === import.meta.url) {
  const url = process.env.SUPABASE_ADMIN_DATABASE_URL
  if (!url) throw new Error('Set SUPABASE_ADMIN_DATABASE_URL for migrations.')
  const db = await openDatabase({ url })
  try {
    await scopedTransaction(db, async tx => {
      if (process.argv.includes('--stack-deploy')) {
        await migrateStackDeploy(tx)
        return migrateGrok(tx)
      }
      if (process.argv.includes('--vps')) {
        await migrateVps(tx)
        return migrateVpsProfiles(tx)
      }
      if (process.argv.includes('--workspace-tools')) {
        await migrateWorkspaceTools(tx)
        await migrateIntegrationCatalog(tx)
        await migrateIntegrationCredentials(tx)
        return migrateAgencyIntegrations(tx)
      }
      if (process.argv.includes('--operations')) return migrateOperations(tx)
      if (process.argv.includes('--billing')) {
        await migrateBilling(tx)
        return migrateBillingEditor(tx)
      }
      await migrateMonitoring(tx)
      await migratePipelineMonitoring(tx)
      await migratePlatformHealth(tx)
      await migrateProjectAdmin(tx)
      if (process.argv.includes('--maintenance')) await migrateMaintenance(tx)
    })
    if (process.argv.includes('--stack-deploy')) console.log('Stack deployment schema ready.')
    else if (process.argv.includes('--vps')) console.log('VPS wallet schema ready.')
    else if (process.argv.includes('--workspace-tools')) console.log('Workspace tools schema ready.')
    else if (process.argv.includes('--operations')) console.log('Orders, inventory, and expense schemas ready.')
    else if (process.argv.includes('--billing')) console.log('Billing schema ready.')
    else console.log(process.argv.includes('--maintenance') ? 'Monitoring and maintenance schemas ready.' : 'Monitoring schema ready.')
  } finally {
    await db.close()
  }
}
