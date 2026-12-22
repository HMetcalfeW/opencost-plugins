// The same options as upload-artifact v4.6.2, src/shared/search.ts
import { readFileSync, statSync } from 'node:fs'
import { create } from '@actions/glob'

const globber = await create(readFileSync('/patterns.txt', 'utf8'), {
  followSymbolicLinks: true, implicitDescendants: true, omitBrokenSymbolicLinks: true, excludeHiddenFiles: true,
})
const files = (await globber.glob()).filter(f => !statSync(f).isDirectory()).map(f => f.replace('/repo/', '')).sort()
console.log(files.join('\n'))
console.log(`\ncoverage files: ${files.filter(f => f.endsWith('coverage.out')).length}`)
