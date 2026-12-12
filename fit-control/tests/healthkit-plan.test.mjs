import {test} from 'node:test';
import assert from 'node:assert/strict';
import {planHealthKitRead} from '../mobile/healthkit-plan.mjs';
for(const selection of [['steps'],['workouts','bodyMass'],['steps','bodyMass','workouts']])test('disabled read intent '+selection.join(','),()=>{const p=planHealthKitRead(selection);assert.equal(p.status,'disabled');assert.equal(p.requestAuthorization,false);assert.equal(p.readHealthData,false);assert.equal(p.writeHealthData,false);assert.deepEqual(p.requestedWriteTypes,[]);assert.equal(p.requestedReadTypes.length,selection.length);assert(Object.isFrozen(p));assert(Object.isFrozen(p.requestedReadTypes));});
for(const selection of [null,[],['steps','steps'],['heartRate'],['bodyMass',{}],['steps','bodyMass','workouts','heartRate']])test('reject invalid selection '+JSON.stringify(selection),()=>assert.throws(()=>planHealthKitRead(selection),RangeError));
