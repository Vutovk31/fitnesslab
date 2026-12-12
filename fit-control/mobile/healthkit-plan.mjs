// C082: decision-only preview. Never requests authorization, reads or writes health data.
// Native trusted provider, encryption and owner release approval are not implemented.
export function planHealthKitRead(selection){
 const allowed=Object.freeze(["steps","bodyMass","workouts"]);
 if(!Array.isArray(selection)||selection.length===0||selection.length>allowed.length||selection.some(x=>typeof x!=="string"||!allowed.includes(x))||new Set(selection).size!==selection.length)throw new RangeError("INVALID_HEALTHKIT_SELECTION");
 return Object.freeze({status:"disabled",reason:"REAL_DATA_RELEASE_GATE_CLOSED",requestedReadTypes:Object.freeze(allowed.filter(x=>selection.includes(x))),requestedWriteTypes:Object.freeze([]),requestAuthorization:false,readHealthData:false,writeHealthData:false});
}
