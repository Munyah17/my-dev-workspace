import { setTimeout as sleep } from 'node:timers/promises'

const origin=new URL(process.env.MYDEV_HEALTH_ORIGIN??'https://my-dev-workspace.vercel.app')
const options=()=>({signal:AbortSignal.timeout(12000),redirect:'error',headers:{'Cache-Control':'no-cache'}})

async function check(){
  const [page,api]=await Promise.all([
    fetch(new URL('/',origin),options()),
    fetch(new URL('/api/health',origin),options()),
  ])
  if(!page.ok) throw Error('Web page returned HTTP '+page.status)
  const asset=(await page.text()).match(/<script\b[^>]*\bsrc="(\/assets\/[^"]+\.js)"/)?.[1]
  if(!asset) throw Error('Web page did not include the application bundle')
  if(!api.ok) throw Error('Workspace API or database returned HTTP '+api.status)
  const health=await api.json()
  if(health.api!=='healthy'||health.database!=='healthy') throw Error('Workspace health response was invalid')
  const script=await fetch(new URL(asset,origin),options())
  if(!script.ok || !script.headers.get('content-type')?.includes('javascript')) throw Error('Application bundle is unavailable')
  await script.body?.cancel()
  if(health.monitoring!=='healthy') throw Error('Monitoring worker health: '+(['unreported','stale'].includes(health.monitoring)?health.monitoring:'unknown'))
}

for(let attempt=1;attempt<=2;attempt++){
  try {
    await check()
    console.log('MyDev production web, API, database and monitoring are healthy.')
    break
  } catch(error){
    console.error('Health observation '+attempt+': '+error.message)
    if(attempt===2){
      console.error('::error::Two consecutive MyDev health checks failed. Review production health and recent deployments.')
      process.exitCode=1
    }else await sleep(10000)
  }
}
