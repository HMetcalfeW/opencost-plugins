#!/usr/bin/env bash
# Each case changes a fresh copy of the repo and runs the check. The outer script mounts it at /repo.
export LC_ALL=C
case_() { # name, expected exit code, change
  rm -rf /tmp/t; cp -r /repo /tmp/t; cd /tmp/t
  eval "$3"
  out=$(./tools/check-manifest 2>&1); rc=$?
  verdict=ok; [ $rc = "$2" ] || { verdict=UNEXPECTED; bad=1; }
  echo "== $1: exit code $rc, expected $2, $verdict"
  [ -z "$out" ] || printf '%s\n' "$out" | sed 's/^/   /'
}
bad=0
echo "bash $BASH_VERSION, $(. /etc/os-release; echo "$PRETTY_NAME")"; echo
case_ "manifest unchanged"          0 ':'
case_ "names in another order"      0 '{ grep "^#" manifest; grep -v "^#" manifest | sort -r; } > m; mv m manifest'
case_ "Windows line endings"        0 'sed -i "s/$/\r/" manifest'
case_ "trailing spaces"             0 'sed -i "s/$/  /" manifest'
case_ "no newline at the end"       0 'printf %s "$(cat manifest)" > m; mv m manifest'
case_ "new plugin, not in manifest" 1 'mkdir pkg/plugins/new; touch pkg/plugins/new/go.mod'
case_ "the same, after --write"     0 'mkdir pkg/plugins/new; touch pkg/plugins/new/go.mod; ./tools/check-manifest --write'
case_ "plugin removed"              1 'rm -r pkg/plugins/openai'
case_ "name listed twice"           1 'echo openai >> manifest'
case_ "name that is not a plugin"   1 'echo nothing >> manifest'
case_ "no manifest"                 1 'rm manifest'
case_ "run outside the repo"        1 'mkdir x; cp -r tools x; cd x'
echo; [ $bad = 0 ] && echo "all cases gave the expected exit code"
