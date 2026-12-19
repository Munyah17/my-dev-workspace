import { setTimeout as sleep } from 'node:timers/promises'
import { openDatabase, scopedTransaction } from '../server/database.js'

// Mirrors Vercel FOCUS billing charges into platform_billing_samples once a day.
// Billing period runs 5th -> 5th; the app projects month-end spend against the
// owner's credit target and raises an in-app notification when it will exceed it.
async function charges(token, team, day) {
  const params = new URLSearchParams({
    from: day.toISOString(), to: new Date(day.getTime() + 86400000).toISOString(), teamId: team,
  })
  const response = await fetch('https://api.vercel.com/v1/billing/charges?' + params, {
    headers: { Authorization: 'Bearer ' + token }, signal: AbortSignal.timeout(30000),
  })
  if (!response.ok) throw Error('Vercel billing API returned HTTP ' + response.status)
  const records = await response.json()
  const byService = new Map()
  for (const record of Array.isArray(records) ? records : records.charges ?? []) {
    if (typeof record.BilledCost !== 'number') continue
    const service = record.ServiceName ?? 'Other'
    byService.set(service, (byService.get(service) ?? 0) + record.BilledCost)
  }
  return [...byService].map(([service, cost]) => ({ day: day.toISOString().slice(0, 10), service, cost }))
}

export async function vercelBillingLane(url, stop) {
  const token = process.env.VERCEL_API_TOKEN
  const team = process.env.VERCEL_TEAM_ID
  if (!url || !token || !team) return
  const db = await openDatabase({ url })
  const query = (sql, args) => scopedTransaction(db, tx => tx.query(sql, args))
  try {
    while (!stop.aborted) {
      try {
        // Yesterday is final; today accumulates and is refreshed each pass.
        const today = new Date(); today.setUTCHours(0, 0, 0, 0)
        const yesterday = new Date(today.getTime() - 86400000)
        const samples = [...await charges(token, team, yesterday), ...await charges(token, team, today)]
        await query('SELECT record_billing_samples($1,$2)', [team, JSON.stringify(samples)])
        await query('SELECT platform_billing_check(19)')
      } catch (error) {
        console.error('Vercel billing retry:', error.code ?? error.name ?? error.message)
      }
      await sleep(6 * 3600 * 1000, undefined, { signal: stop }).catch(() => {})
    }
  } finally {
    await db.close()
  }
}
