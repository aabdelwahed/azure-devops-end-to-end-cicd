'use strict';
const controls = Object.freeze([
  {id:'review',label:'Independent code review',required:true},
  {id:'tests',label:'Automated tests passed',required:true},
  {id:'security',label:'Security scan accepted',required:true},
  {id:'artifact',label:'Artifact checksum verified',required:true},
  {id:'staging',label:'Staging smoke tests passed',required:true},
  {id:'approval',label:'Deployment approval recorded',required:true},
  {id:'rollback',label:'Rollback artifact and procedure verified',required:true},
  {id:'monitoring',label:'Monitoring and alert routing checked',required:false},
  {id:'runbook',label:'Runbook and support owner confirmed',required:false},
  {id:'communication',label:'Change communication completed',required:false}
].map(Object.freeze));
const sha = /^[a-f0-9]{40}$/;
function evaluate(input) {
  if (!input || typeof input !== 'object' || Array.isArray(input) || Object.keys(input).sort().join(',') !== 'candidate,statuses') throw new Error('Expected candidate and statuses');
  const {candidate,statuses}=input;
  if (typeof candidate !== 'string' || (candidate !== '' && !sha.test(candidate))) throw new Error('Candidate must be a full lowercase Git SHA or empty');
  if (!statuses || typeof statuses !== 'object' || Array.isArray(statuses) || Object.keys(statuses).length !== controls.length) throw new Error('Supply exactly one status for each control');
  for (const {id} of controls) if (!Object.hasOwn(statuses,id) || !['pending','pass','fail'].includes(statuses[id])) throw new Error('Invalid control status');
  const passed=controls.filter(c=>statuses[c.id]==='pass').length;
  const failed=controls.filter(c=>statuses[c.id]==='fail').map(c=>c.id);
  const blockers=controls.filter(c=>c.required && statuses[c.id]!=='pass').map(c=>c.id);
  const score=Math.round(100*passed/controls.length);
  return {candidate,score,passed,pending:controls.length-passed-failed.length,failed,blockers,decision:sha.test(candidate)&&!blockers.length&&!failed.length&&score>=80?'READY_FOR_REVIEW':'HOLD',policy:'1.0'};
}
module.exports={controls,evaluate};
