// Follows the integration-test-runner job up to its test step and prints which fake secrets that
// step can read. It runs the real secrets-to-env-action if the job uses it. Other actions are
// skipped. Not a real GitHub Actions run.
import { execFileSync } from 'node:child_process'
import { mkdtempSync, readFileSync, writeFileSync } from 'node:fs'

const [workflowFile, actionFile, secretsFile] = process.argv.slice(2)
const secrets = JSON.parse(readFileSync(secretsFile, 'utf8'))
const job = JSON.parse(readFileSync(workflowFile, 'utf8')).jobs['integration-test-runner']

const fill = value => String(value)
  .replace(/\$\{\{\s*toJSON\(secrets\)\s*\}\}/g, () => JSON.stringify(secrets))
  .replace(/\$\{\{\s*secrets\.(\w+)\s*\}\}/g, (_, name) => secrets[name] ?? '')
const fillAll = (block = {}) => Object.fromEntries(Object.entries(block).map(([k, v]) => [k, fill(v)]))

// GITHUB_ENV holds NAME<<DELIMITER, the value, then DELIMITER
function readEnvFile(file) {
  const env = {}, lines = readFileSync(file, 'utf8').split('\n')
  while (lines.length) {
    const start = lines.shift().match(/^(.+?)<<(.+)$/)
    if (!start) continue
    const value = []
    while (lines[0] !== start[2]) value.push(lines.shift())
    env[start[1]] = value.join('\n')
  }
  return env
}

const jobEnv = fillAll(job.env)
for (const step of job.steps) {
  if (step.uses?.startsWith('oNaiPs/secrets-to-env-action@')) {
    const file = `${mkdtempSync('/tmp/env-')}/github_env`
    writeFileSync(file, '')
    const inputs = Object.fromEntries(Object.entries(fillAll(step.with)).map(([k, v]) => [`INPUT_${k.toUpperCase()}`, v]))
    execFileSync('node', [actionFile], { env: { PATH: process.env.PATH, GITHUB_ENV: file, ...inputs } })
    Object.assign(jobEnv, readEnvFile(file))
    console.log(`ran ${step.uses}`)
  }
  if (step.name === 'run integration tests') {
    // A child process, as the harness and the plugins are.
    const seen = execFileSync('env', { env: { PATH: process.env.PATH, ...jobEnv, ...fillAll(step.env) }, encoding: 'utf8' })
    console.log(`\n== can the step "${step.name}" read the secret?`)
    for (const [name, value] of Object.entries(secrets)) console.log(`${name.padEnd(22)}${seen.includes(value) ? 'yes' : 'no'}`)
  }
}
console.log(`\n== third-party access and token\njob uses secrets-to-env-action: ${job.steps.some(s => s.uses?.startsWith('oNaiPs/')) ? 'yes' : 'no'}`)
const wf = JSON.parse(readFileSync(workflowFile, 'utf8'))
console.log(`token permissions: ${wf.permissions ? JSON.stringify(wf.permissions) : 'not set, so the repo default applies'}`)
const checkout = job.steps.find(s => s.uses?.startsWith('actions/checkout@'))
console.log(`checkout keeps its credentials on disk: ${checkout.with['persist-credentials'] === false ? 'no' : 'yes'}`)
