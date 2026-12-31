#!/usr/bin/env bash
# Offline checks of the cbom and cbom_type inputs of action.yaml.
# Run from the repository root: bash test/cbom-inputs.test.sh
# Needs bash, python3 with PyYAML and git. Prints one line "ok <id>" or "not ok <id>: <why>" per case
# and exits with a status other than 0 when a case fails.
set -uo pipefail

BASE_COMMIT=fc85cd835
failures=0

result() {
  if [[ "$2" -eq 0 ]]; then echo "ok $1"; else echo "not ok $1: $3"; failures=$((failures + 1)); fi
}

if [[ ! -f action.yaml ]]; then
  echo "run from the repository root: bash test/cbom-inputs.test.sh" >&2
  exit 2
fi

out="$(python3 - <<'PY' 2>&1
import yaml
doc = yaml.safe_load(open('action.yaml', encoding='utf-8'))
i = doc['inputs']
assert 'cbom' in i and i['cbom'].get('default') == 'false' and i['cbom'].get('required') is False, 'cbom input'
assert 'cbom_type' in i and i['cbom_type'].get('default') == '' and i['cbom_type'].get('required') is False, 'cbom_type input'
names = list(i)
assert names.index('cbom') == names.index('codeql_language') + 1, 'cbom does not follow codeql_language'
assert names.index('cbom_type') == names.index('cbom') + 1, 'cbom_type does not follow cbom'
PY
)"
result 1-inputs-exist $? "${out}"

out="$(python3 - <<'PY' 2>&1
import yaml
doc = yaml.safe_load(open('action.yaml', encoding='utf-8'))
steps = doc['runs']['steps']
sbom = [s for s in steps if s.get('id') == 'sbom'][0]
w = sbom.get('with', {})
assert w.get('cbom') == '${{inputs.cbom}}', 'sbom step cbom'
assert w.get('cbom_type') == '${{inputs.cbom_type}}', 'sbom step cbom_type'
for s in steps:
    if s is sbom:
        continue
    text = yaml.safe_dump(s)
    assert 'cbom' not in text, 'another step names cbom: %s' % s.get('name')
PY
)"
result 2-sbom-step-passes-inputs $? "${out}"

removed="$(git diff -U0 "${BASE_COMMIT}" -- action.yaml | grep -E '^-([^-]|$)')"
pins_new="$(grep 'relizaio/rearm-actions/' action.yaml)"
pins_base="$(git show "${BASE_COMMIT}:action.yaml" | grep 'relizaio/rearm-actions/')"
if [[ -z "${removed}" && "${pins_new}" == "${pins_base}" && "$(printf '%s\n' "${pins_new}" | wc -l)" -eq 5 ]]; then
  result 3-additions-only-pins-unchanged 0
else
  result 3-additions-only-pins-unchanged 1 "removed lines or changed rearm-actions pins"
fi

[[ ${failures} -eq 0 ]]
