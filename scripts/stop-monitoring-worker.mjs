import { setTimeout as sleep } from 'node:timers/promises'

const machine=process.env.FLY_WORKER_MACHINE_ID
const token=process.env.FLY_WORKER_TOKEN

async function fly(path='',method='GET',body){
  const response=await fetch('https://api.machines.dev/v1/apps/mydev-monitoring-worker/machines/'+machine+path,{
    method,redirect:'error',signal:AbortSignal.timeout(12000),
    headers:{Authorization:'Bearer '+token,...(body?{'Content-Type':'application/json'}:{})},
    body:body?JSON.stringify(body):undefined,
  })
  if(!response.ok) throw Error('Fly returned HTTP '+response.status+'. Check the authorized machine in Fly.')
  if(method==='GET') return response.json()
  await response.body?.cancel()
}

async function stop(){
  if(!/^[a-f0-9]{8,32}$/.test(machine??'')||!token) throw Error('Configure the approved worker machine ID and app-scoped Fly token.')
  const initial=await fly()
  if(initial.id!==machine) throw Error('Fly returned a different machine than the approved worker machine.')
  if(initial.state==='stopped'){
    console.log('Fly worker is already stopped.')
    return
  }
  await fly('/stop','POST',{signal:'SIGTERM',timeout:120})
  for(let attempt=0;attempt<8;attempt++){
    await sleep(5000)
    if((await fly()).state==='stopped'){
      console.log('Fly monitoring worker stopped.')
      return
    }
  }
  throw Error('The worker did not confirm stopped after one stop request. Check Fly logs before further action.')
}

try{await stop()}
catch(error){console.error('::error::'+error.message);process.exitCode=1}
