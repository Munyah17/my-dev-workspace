import { setTimeout as sleep } from 'node:timers/promises'

const publicHealth='https://my-dev-workspace.vercel.app/api/health'
const machine=process.env.FLY_WORKER_MACHINE_ID
const token=process.env.FLY_WORKER_TOKEN

async function health(){
  const response=await fetch(publicHealth,{
    redirect:'error',headers:{'Cache-Control':'no-cache'},signal:AbortSignal.timeout(10000),
  })
  if(!response.ok) throw Error('The MyDev API is unavailable. Investigate before touching the worker.')
  const result=await response.json()
  if(result.api!=='healthy'||result.database!=='healthy') throw Error('The MyDev API or database is unhealthy.')
  return result.monitoring
}

async function fly(path='',method='GET'){
  const response=await fetch('https://api.machines.dev/v1/apps/mydev-monitoring-worker/machines/'+machine+path,{
    method,redirect:'error',headers:{Authorization:'Bearer '+token},signal:AbortSignal.timeout(12000),
  })
  if(!response.ok) throw Error('Fly returned HTTP '+response.status+'. Check the authorized machine in Fly.')
  if(method==='GET') return response.json()
  await response.body?.cancel()
}

async function recover(){
  if(!/^[a-f0-9]{8,32}$/.test(machine??'')||!token) throw Error('Configure the approved worker machine ID and app-scoped Fly token.')
  const initial=await health()
  if(initial==='healthy'){
    console.log('Worker heartbeats are already healthy.')
    return
  }
  if(!['stale','unreported'].includes(initial)) throw Error('Cannot determine worker health.')
  const state=await fly()
  if(state.id!==machine || state.state!=='stopped') throw Error('Fly has not confirmed that the specified worker is stopped. Review it manually.')
  if(await health()==='healthy'){
    console.log('Worker heartbeats recovered before the start request.')
    return
  }
  await fly('/start','POST')
  for(let attempt=0;attempt<8;attempt++){
    await sleep(5000)
    if(await health()==='healthy'){
      console.log('Fly worker started and both monitor lanes reported healthy.')
      return
    }
  }
  throw Error('The worker did not report healthy after one start attempt. Check Fly logs before further action.')
}

try{await recover()}
catch(error){console.error('::error::'+error.message);process.exitCode=1}
