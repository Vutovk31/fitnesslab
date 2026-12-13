// Test-only entry, copied into disposable mobile directory by CI. Never shipped.
import {Capacitor} from '@capacitor/core';
import {CapacitorSQLite,SQLiteConnection} from '@capacitor-community/sqlite';
import {startNativeDiary} from './native-bootstrap.mjs';
import {persistentDiary} from './persistent-diary.mjs';
const date='2026-01-15', name='FC085NATIVE';
const assert=(ok,message)=>{if(!ok)throw Error(message);};
const status=document.getElementById('connection-status');
const form={name,meal_type:'breakfast',preparation:'unknown',amount:'150',unit:'g',basis_amount:'100',basis_unit:'g',kcal:'200',protein_g:'10',fat_g:'8',carbs_g:'22',source_kind:'estimate',source_reference:'',local_date:date,timezone:'UTC'};
function mount(doc,config){
 const ready=(async()=>{
  const c=persistentDiary({...config,date});
  assert(await c.selectDate(date),'initial read');
  const ack=async()=>{
   const r=c.snapshot().recovery;
   assert(r.status==='committed','journal commit missing');
   assert(await c.acknowledgeRecovery(r.sequence,r.status,true),'test journal acknowledgement');
  };
  const totals=(expected)=>{
   const s=c.snapshot();
   for(const [i,k] of ['kcal','protein_g','fat_g','carbs_g'].entries())assert(s.view.cards[k].confirmed.total===expected[i],'macro '+k);
  };
  const rows=await config.store.list(date);
  if(rows.length===0){
   const made=await c.save(form,'confirm');
   assert(made.committed&&made.refreshed&&made.entry.revision===1,'create');
   totals([300,15,12,33]);await ack();
   const changed=await c.save({...form,amount:'200'},'edit',{id:made.entry.id,revision:1});
   assert(changed.committed&&changed.refreshed&&changed.entry.revision===2,'update');
   totals([400,20,16,44]);await ack();
   status.textContent='FC085_NATIVE_CREATE_UPDATE_PASS';
  }else{
   assert(rows.length===1&&rows[0].food.name===name&&rows[0].revision===2&&rows[0].status==='confirmed','restart row');
   totals([400,20,16,44]);
   const removed=await c.remove(rows[0].id,2);
   assert(removed.committed&&removed.refreshed&&removed.entry.revision===3,'remove');
   totals([0,0,0,0]);await ack();
   const final=await config.store.list(date);
   assert(final.length===1&&final[0].status==='deleted'&&final[0].revision===3,'tombstone');
   status.textContent='FC085_NATIVE_RESTART_DELETE_PASS';
  }
  return true;
 })().catch(e=>{status.textContent='FC085_NATIVE_FAIL '+e.message;console.error(e.message);return false;});
 return {ready};
}
startNativeDiary({capacitor:Capacitor,makeManager:()=>new SQLiteConnection(CapacitorSQLite),doc:document,privacyMode:__FIT_CONTROL_PRIVACY_MODE__,mount,config:{date,timezone:'UTC',targets:{kcal:null,protein_g:null,fat_g:null,carbs_g:null},idFactory:()=>crypto.randomUUID(),clock:()=>new Date().toISOString(),approve:message=>window.confirm(message)}}).catch(()=>{status.textContent='FC085_NATIVE_FATAL';});
