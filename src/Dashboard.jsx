import { useRecord } from './useRecord.js'

const formatDate = value => value ? new Date(value).toLocaleString() : '—'

function Metric({ label, value }) {
  return <div className="panel metric"><span>{label}</span><strong>{value}</strong></div>
}

const healthBadge = item => item.paused ? ['Paused', ''] : item.needs_attention ? ['Needs attention', 'status-warning']
  : item.stale ? ['Stale', 'status-warning'] : item.health === 'healthy' ? ['Healthy', 'status-success']
  : item.health === 'failing' ? ['Failing', 'status-error'] : [item.health || 'Unknown', '']

export default function Dashboard({ user, api, revision, tickets, projects, notifications, monitoring }) {
  const billing = useRecord(api, user.agency ? 'monitoring/billing' : null, revision)
  const open = tickets.filter(item => item.state !== 'Resolved')
  const unread = notifications.filter(item => !item.read)
  const monitors = monitoring?.monitors ?? []
  const incidents = monitoring?.incidents ?? []
  const healthy = monitors.filter(item => !item.paused && !item.needs_attention && !item.stale && item.health === 'healthy').length
  const failing = monitors.filter(item => !item.paused && !item.stale && item.health === 'failing').length
  const stale = monitors.filter(item => !item.paused && !item.needs_attention && item.stale).length
  return <>
    <div className="metrics">
      <Metric label="Open tickets" value={open.length} />
      <Metric label="Unread updates" value={unread.length} />
      <Metric label="Projects" value={projects.length} />
      {user.agency && <Metric label="Active incidents" value={incidents.length} />}
      {user.agency && <Metric label="Apps healthy" value={`${healthy} / ${monitors.filter(item => !item.paused).length}`} />}
      {user.agency && billing.value && <Metric label="Vercel spend" value={`$${billing.value.spent}`} />}
    </div>
    {user.agency && billing.value && <section className="panel">
      <h2>Vercel spend</h2>
      <div className="row"><div>
        <strong>${billing.value.spent} spent · projected ${billing.value.projected} by {billing.value.periodEnd}</strong>
        <small>Billing period {billing.value.periodStart} → {billing.value.periodEnd} · day {billing.value.daysElapsed} of {billing.value.daysInPeriod} · target ${billing.value.target}</small>
        {billing.value.projected > billing.value.target && <small>Projected over target — trim heavy services or pause non-essential apps</small>}
      </div></div>
      {billing.value.services?.slice(0, 5).map(item => <div className="row" key={item.service}>
        <div><strong>{item.service}</strong><small>${Number(item.cost).toFixed(2)} this period</small></div>
      </div>)}
    </section>}
    {user.agency && <section className="panel">
      <h2>Apps overview</h2>
      {monitors.length ? monitors.map(item => <a className="row ticket-link" key={item.id} href={'#apps/' + item.id}>
        <div><strong>{item.project} · {item.name}</strong>
          <small>{item.environment} · Last check {formatDate(item.last_check)}</small></div>
        <span className={'badge ' + healthBadge(item)[1]}>{healthBadge(item)[0]}</span>
      </a>) : <p className="empty">No apps monitored yet.</p>}
    </section>}
    {user.agency && incidents.length > 0 && <section className="panel">
      <h2>Open incidents</h2>
      {incidents.map(item => <a className="row ticket-link" key={item.id} href={'#incident/' + item.id}>
        <div><strong>{item.project} · {item.step || item.name}</strong><small>Updated {formatDate(item.updated_at)} · {item.failure_count} failures</small></div>
        <span className={item.planned ? 'badge status-warning' : 'badge status-error'}>{item.planned ? 'Planned maintenance' : 'Active incident'}</span>
      </a>)}
    </section>}
    <section className="panel">
      <h2>Recent notifications</h2>
      {notifications.slice(0, 8).length ? notifications.slice(0, 8).map(item => <div key={item.id} className="row">
        <a href={item.incident_id ? '#incident/' + item.incident_id : item.monitor_id ? '#apps/' + item.monitor_id : '#inbox/' + item.ticket_id}>
          <strong>{item.subject}</strong><small>{formatDate(item.created_at)}</small></a>
        {!item.read && <span className="badge">Unread</span>}
      </div>) : <p className="empty">New ticket activity will appear here.</p>}
    </section>
    <section className="panel">
      <h2>Open tickets</h2>
      {open.length ? open.map(item => <a className="row ticket-link" key={item.id} href={'#inbox/' + item.id}>
        <div><strong>{item.subject}</strong><small>{item.project}</small></div>
        <span className="badge">{item.state}</span>
      </a>) : <p className="empty">No open tickets.</p>}
    </section>
  </>
}
