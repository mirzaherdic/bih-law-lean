#!/usr/bin/env node
// The runner's helper commands (.agent/runner.json "commands"). This project has no
// deployments, batches or release train: work is done when its PR merges to main. So a
// checkpoint always finds nothing to ship and starts no AI session.
//   runner-state.mjs batch --branch <b>
//   runner-state.mjs manifest --branch <b> --from <sha> --to <sha>
//   runner-state.mjs merge-forward | production
import { execFileSync } from 'node:child_process'

const [command, ...args] = process.argv.slice(2)
const arg = (name) => { const i = args.indexOf(`--${name}`); return i >= 0 ? args[i + 1] : undefined }
const sha = (branch) => {
  try { return execFileSync('git', ['rev-parse', `origin/${branch}`], { encoding: 'utf8' }).trim() }
  catch { return execFileSync('git', ['rev-parse', 'HEAD'], { encoding: 'utf8' }).trim() }
}
let out
switch (command) {
  case 'batch': {
    const branch = arg('branch') ?? 'main'
    const head = sha(branch)
    out = { branch, sha: head, previousSha: head, previousBranch: branch, hasChanges: false, pullRequests: [] }
    break
  }
  case 'manifest':
    out = { branch: arg('branch') ?? 'main', from: arg('from') ?? '', to: arg('to') ?? '', pullRequests: [], issueIds: [] }
    break
  case 'merge-forward':
  case 'production':
    out = { ok: true, note: 'bih-law has no release train' }
    break
  default:
    console.error(`Unknown command ${command}`)
    process.exit(1)
}
console.log(JSON.stringify(out))
