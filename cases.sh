#!/usr/bin/env bash
# Runs inside the container. /src is the repo at one commit, /out is where results go.
set -uo pipefail
export CGO_ENABLED=0 GOFLAGS=-buildvcs=false
cp -r /src /work && cd /work
for name in first broken stuck crashing invalid last; do
  mkdir -p pkg/plugins/$name/cmd/main pkg/plugins/$name/cmd/validator/main
  cp /fake/plugin/main.go pkg/plugins/$name/cmd/main/; cp /fake/validator/main.go pkg/plugins/$name/cmd/validator/main/
done
go work init ./pkg/common ./pkg/test
go build -o /tmp/harness pkg/test/pkg/executor/main/main.go || exit 1
{ go run pkg/plugins/first/cmd/main/main.go; go run pkg/plugins/first/cmd/validator/main/main.go x; } >/dev/null 2>&1 # warm the build cache

export FIRST_CONFIG='{"fake": "value"}' BROKEN_CONFIG='{"fake": "value"}' STUCK_CONFIG='{"fake": "value"}' CRASHING_CONFIG='{"fake": "value"}' INVALID_CONFIG='{"fake": "value"}' LAST_CONFIG='{"fake": "value"}'
LIMIT=180
result=/out/result.txt; : > /out/full-log.txt
{ echo "commit: $COMMIT"; go version; echo
  echo "Fake plugins, in the order given: first (works), then the one with the problem, then last (works)."; echo
  echo "A run that is still going after $LIMIT seconds is stopped and shown as 'stopped'."; echo
  printf '%-34s%-11s%-9s%-22s%-16s%s\n' case "exit code" seconds validated "still running" "files left in the temp folder"; } > $result
# Plugin processes get the config path as their argument, so that is how they are found.
plugin_pids() { grep -lzE '_config\.json' /proc/[0-9]*/cmdline 2>/dev/null | cut -d/ -f3; }
plugins_running() { local p; for p in $(plugin_pids); do tr '\0' '\n' < /proc/$p/cmdline 2>/dev/null | sed -nE 's#.*/([a-z]+)_config\.json.*#\1#p'; done | sort -u | paste -sd, ; }
stop_plugins() { local p; for p in $(plugin_pids); do kill -9 $p 2>/dev/null; done; }
case_() { # name, harness arguments
  export TMPDIR=$(mktemp -d); local name=$1; shift
  local began=$SECONDS; timeout -k 5 $LIMIT /tmp/harness "$@" > /tmp/log 2>&1; local rc=$? took=$((SECONDS - began))
  [ $rc = 124 ] || [ $rc = 137 ] && rc=stopped
  local running=$(plugins_running)
  { echo "=== $name: harness $*"; sed "s#$TMPDIR#TMPDIR#g" /tmp/log; echo "exit code: $rc"; echo; } >> /out/full-log.txt
  local ran=$(grep -oE 'fake validator ran for [a-z]+' /tmp/log | awk '{print $NF}' | sort -u | paste -sd, )
  local left=$(cd $TMPDIR && ls | grep -E '_config\.json|_response_|^plugin-build-' | sed -E 's/(_config\.json|_response_|plugin-build-).*/\1*/' | sort | uniq -c | awk '{print $2 (($1>1)?" x"$1:"")}' | paste -sd, | sed 's/,/, /g')
  printf '%-34s%-11s%-9s%-22s%-16s%s\n' "$name" $rc $took "${ran:-none}" "${running:-none}" "${left:-none}" >> $result
  stop_plugins
  unset TMPDIR
}
case_ "all work"                       --plugins=first,last
case_ "second has no config"           --plugins=first,noconfig,last
case_ "second fails to start"          --plugins=first,broken,last
case_ "second hangs while starting"    --plugins=first,stuck,last
case_ "second crashes while answering" --plugins=first,crashing,last
case_ "second's validator fails"       --plugins=first,invalid,last
case_ "none has a config"              --plugins=noconfig,missing
case_ "invalid flag"                   --no-such-flag

cd pkg/test && GOWORK=off go test -count=1 -v ./... > /out/unit-tests.txt 2>&1
{ echo; echo "== unit tests in pkg/test: exit code $?"
  grep -cE '^ *--- PASS' /out/unit-tests.txt | sed 's/$/ passed, subtests included/'; grep -cE '^ *--- FAIL' /out/unit-tests.txt | sed 's/$/ failed/'
  grep 'no test files' /out/unit-tests.txt; } >> $result
exit 0
