#!/usr/bin/env bash
# Lê o relatório JSON do Credo e abre uma issue no GitHub para cada
# ocorrência de Duplicated Code que ainda não tenha issue aberta.
#
# Uso: report_smells.sh credo.json
# Precisa de: gh (GitHub CLI), jq e a variável GH_TOKEN.
set -euo pipefail

REPORT="$1"
LABEL="code-smell"

gh label create "$LABEL" --color D93F0B \
  --description "Code smell detectado pelo pipeline de CI/CD" --force

# O Credo reporta cada par duas vezes (A -> B e B -> A). Agrupamos pelo par
# de arquivos em ordem alfabética para gerar uma única issue por duplicação.
jq -c '
  [.issues[]
   | select(.check == "Credo.Check.Design.DuplicatedCode")
   | (.message | capture("found in (?<other>[^:]+):")) as $m
   | {file: .filename, line: .line_no, message: .message,
      pair: ([.filename, $m.other] | sort)}]
  | group_by(.pair)
  | .[]
  | {pair: .[0].pair, locations: map({file, line, message})}
' "$REPORT" | while read -r smell; do
  file_a=$(jq -r '.pair[0]' <<<"$smell")
  file_b=$(jq -r '.pair[1]' <<<"$smell")
  title="Duplicated Code: $file_a <-> $file_b"

  # Não duplica a issue se ela já estiver aberta.
  existing=$(gh issue list --state open --label "$LABEL" --search "\"$title\" in:title" \
    --json title --jq "map(select(.title == \"$title\")) | length")

  if [ "$existing" -gt 0 ]; then
    echo "Issue já aberta: $title"
    continue
  fi

  locations=$(jq -r '.locations[] | "- `\(.file)\(if .line then ":\(.line)" else "" end)`: \(.message)"' <<<"$smell")

  body=$(cat <<EOF
O pipeline de CI/CD detectou o code smell **Duplicated Code** (checagem \`Credo.Check.Design.DuplicatedCode\`).

**Ocorrências:**
$locations

**Commit:** ${GITHUB_SHA:-local}
**Execução:** ${GITHUB_SERVER_URL:-}/${GITHUB_REPOSITORY:-}/actions/runs/${GITHUB_RUN_ID:-}

**Como resolver:** extraia o trecho repetido para uma função compartilhada e use essa função nos dois lugares. Para conferir localmente, rode \`mix credo --strict\`.
EOF
)

  gh issue create --title "$title" --label "$LABEL" --body "$body"
  echo "Issue criada: $title"
done
