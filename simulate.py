"""Follows the label workflows: their `if:` conditions and `run:` scripts, with a fake `gh` and `curl`.

Third-party label actions are not run. Each one counts as the label change it is named after.
Not a real GitHub Actions run.
"""
import json, os, re, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROLES = ["none", "read", "triage", "write", "maintain", "admin"]
MAINTAINERS = ROLES[2:]
TOKEN = re.compile(r"\s*(?:'([^']*)'|(\|\||&&|==|!=|!|\(|\)|\.)|([A-Za-z_][\w-]*))")


def evaluate(expression, context):
    """The small part of GitHub's expression language that these workflows use."""
    tokens, pos, text = [], 0, expression.strip()
    while pos < len(text):
        m = TOKEN.match(text, pos)
        if not m:
            raise SyntaxError(f"cannot read {text[pos:]!r}")
        tokens.append(("text", m[1]) if m[1] is not None else ("op", m[2]) if m[2] else ("name", m[3]))
        pos = m.end()
    tokens.append((None, None))

    def accept(*ops):
        if tokens[0][0] == "op" and tokens[0][1] in ops:
            return tokens.pop(0)[1]

    def either():
        value = both()
        while accept("||"):
            other = both(); value = value or other
        return value

    def both():
        value = compare()
        while accept("&&"):
            other = compare(); value = value and other
        return value

    def compare():
        value = single()
        while op := accept("==", "!="):
            same = str(value or "").lower() == str(single() or "").lower()
            value = same if op == "==" else not same
        return value

    def single():
        if accept("!"):
            return not single()
        if accept("("):
            value = either()
            if not accept(")"):
                raise SyntaxError(expression)
            return value
        kind, value = tokens.pop(0)
        if kind == "text":
            return value
        if kind != "name" or value not in context:
            raise SyntaxError(f"unknown name {value!r} in {expression!r}")
        value = context[value]
        while accept("."):
            value = (value or {}).get(tokens.pop(0)[1])
        return value

    result = either()
    if tokens != [(None, None)]:
        raise SyntaxError(expression)
    return result


def fill(value, context):
    return re.sub(r"\$\{\{(.*?)\}\}", lambda m: str(evaluate(m[1], context) or ""), str(value))


def run(workflow, event, action, role="none", labelled=False, lookup="ok", change="ok"):
    """Returns (label changes, exit codes, labelled afterwards, API calls)."""
    context = {"steps": {}, "github": {
        "event_name": event, "actor": "the-actor", "repository": "opencost/opencost-plugins", "token": "fake-token",
        "event": {"action": action, "issue": {"number": 62}}}}
    (job,) = workflow["jobs"].values()
    changes, codes = [], []
    with tempfile.TemporaryDirectory() as tmp:
        log, label = f"{tmp}/calls", f"{tmp}/label"
        open(log, "w").close()
        open(label, "w").write("yes" if labelled else "no")
        for step in job["steps"]:
            condition = re.sub(r"^\$\{\{(.*)\}\}$", r"\1", step.get("if", "'true'").strip(), flags=re.S)
            if not evaluate(condition, context):
                continue
            if "uses" in step:
                added = "add-label" in step["uses"] or "labeler" in step["uses"]
                changes.append("add" if added else "remove")
                open(label, "w").write("yes" if added else "no")
                codes.append(0)
                continue
            output = f"{tmp}/output"
            open(output, "w").close()
            env = {"PATH": f"{HERE}/fake-bin:{os.environ['PATH']}", "GITHUB_OUTPUT": output, "FAKE_LOG": log,
                   "FAKE_LABEL": label, "FAKE_ROLE": role, "FAKE_LOOKUP": lookup, "FAKE_CHANGE": change}
            for block in (job.get("env", {}), step.get("env", {})):
                env.update({k: fill(v, context) for k, v in block.items()})
            done = subprocess.run(["bash", "-e", "-c", fill(step["run"], context)], env=env, capture_output=True, text=True)
            codes.append(done.returncode)
            found = re.findall(r"^::set-output name=(\w+)::(.*)$", done.stdout, re.M)
            found += [line.split("=", 1) for line in open(output).read().splitlines()]
            context["steps"][step.get("id")] = {"outputs": {k: v.strip() for k, v in found}}
            if done.returncode:
                break
        calls = open(log).read().splitlines()
        changes += ["add" if " POST " in c else "remove" for c in calls if " POST " in c or " DELETE " in c]
        return changes, codes, open(label).read() == "yes", calls


def wanted(event, action, role):
    if action == "closed":
        return "remove"
    if role in MAINTAINERS:
        return "remove" if event == "issue_comment" else "-"
    return "add"


follow_up, triage = (json.load(open(path)) for path in sys.argv[1:3])

print("\n== needs-follow-up: what the bot does, by the role of the person who acted")
print("   (* marks a cell that differs from the table in the PR)")
print(f"{'':26}" + "".join(f"{r:<10}" for r in ROLES))
wrong = total = 0
for event, action in [("issues", "opened"), ("issues", "reopened"), ("issue_comment", "created"), ("issues", "closed")]:
    cells = []
    for role in ROLES:
        seen = set()
        for labelled in (True, False):
            changes, codes, after, _ = run(follow_up, event, action, role, labelled)
            want = wanted(event, action, role)
            end = {"add": True, "remove": False, "-": labelled}[want]
            ok = ("+".join(changes) or "-") == want and after == end and not any(codes)
            total += 1; wrong += not ok
            seen.add(("+".join(changes) or "-") + ("" if ok else "*"))
        cells.append("/".join(sorted(seen)))
    print(f"{event + ' ' + action:26}" + "".join(f"{c:<10}" for c in cells))
print(f"{total - wrong} of {total} runs as intended (4 events, 6 roles, label present and absent)")

print("\n== needs-triage, on a new issue")
changes, codes, _, calls = run(triage, "issues", "opened")
print(f"label change: {'+'.join(changes)}, exit codes {codes}")
print("\n".join(calls) or "made by a third-party action, not run here")

if any("gh api" in step.get("run", "") for job in follow_up["jobs"].values() for step in job["steps"]):
    print("\n== when a GitHub API call fails")
    print(f"{'case':50}{'job':8}{'label before':14}label afterwards")
    for name, args, how in [
        ("role lookup answers 403, comment", ("issue_comment", "created", "admin"), {"lookup": "403"}),
        ("role lookup answers 404, comment", ("issue_comment", "created", "admin"), {"lookup": "404"}),
        ("role lookup has no network, new issue", ("issues", "opened", "admin"), {"lookup": "network"}),
        ("role lookup would fail, issue closed", ("issues", "closed", "none"), {"lookup": "403"}),
        ("label already gone (404), maintainer comment", ("issue_comment", "created", "admin"), {"labelled": False}),
        ("removing the label answers 403, issue closed", ("issues", "closed", "none"), {"change": "403"}),
        ("adding the label answers 403, comment", ("issue_comment", "created", "none"), {"change": "403"}),
    ]:
        how = {"labelled": True, **how}
        _, codes, after, _ = run(follow_up, *args, **how)
        print(f"{name:50}{'fails' if any(codes) else 'passes':8}{'present' if how['labelled'] else 'gone':14}{'present' if after else 'gone'}")
