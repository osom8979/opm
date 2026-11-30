#!/usr/bin/env bash
# Claude Code PreToolUse hook: block tool calls that point at secret files
# (.env*, .dev.vars*) before they run.
#
#   Bash                    the command names a secret file, or a glob such as
#                           `.dev*` that expands to one
#   Read/Edit/Write/Grep/   the target path's file name is a secret file
#   NotebookEdit
#
# Example files (.env.example, .dev.vars.example) are allowed.
#
# The Read/Edit deny rules in settings.json only reach files under the working
# directory; this hook covers paths outside it and Bash commands.
# Exit code 2 blocks the call and returns stderr to Claude.
#
# This catches mistakes; it is not a security boundary. A command that builds
# the name from variables, or reads files without naming them (`grep -r KEY .`),
# still gets through.

payload=$(cat)

if path=$(printf '%s' "$payload" | jq -r '.tool_input.file_path // .tool_input.notebook_path // .tool_input.path // empty' 2>/dev/null) &&
  cmd=$(printf '%s' "$payload" | jq -r '.tool_input.command // empty' 2>/dev/null); then
  :
else
  # No jq, or unreadable input: scan the whole payload as if it were a command.
  # Blocking too much is better than letting everything through.
  path=
  cmd=${payload//\\n/ }
fi

# .env / .dev.vars and any dotted suffix (.local, .production, ...).
secret='^\.(env|dev\.vars)(\.[A-Za-z0-9_-]+)*$'
example='^\.(env|dev\.vars)\.example$'

is_secret() {
  [[ $1 =~ $secret && ! $1 =~ $example ]]
}

hits=()

# File tools: only the last path component matters.
if [[ -n $path ]] && is_secret "${path##*/}"; then
  hits+=("${path##*/}")
fi

if [[ -n $cmd ]]; then
  # Scan the command as written and a copy without quotes and backslashes, so a
  # name split by quoting (.d""ev.vars) is still seen. `.env/` is a directory
  # (a Python virtualenv), not a file.
  text=$cmd$'\n'${cmd//[\"\'\\]/}
  text=${text//.env\//_/}

  # 1) Literal names. Cut the text at every character that cannot be part of a
  #    file name; a piece that is a secret file name is a hit. process.env,
  #    import.meta.env, .envrc and --env do not produce such a piece.
  pieces=$(printf '%s\n' "$text" | tr -c 'A-Za-z0-9_.-' '\n') || {
    echo "Blocked: cannot inspect the command (tr failed)." >&2
    exit 2
  }
  while IFS= read -r word; do
    word=${word%"${word##*[!.]}"} # drop trailing dots: "cat .env."
    is_secret "$word" && hits+=("$word")
  done <<<"$pieces"

  # 2) Globs. A word starting with a dot and a letter that matches a secret file
  #    name is a hit (cat .dev*, cat .dev.var?.production). A bare `.*` is left
  #    alone: it is common in find/grep arguments.
  candidates=(.env .env.local .env.development .env.production
    .dev.vars .dev.vars.development .dev.vars.production)
  read -r -d '' -a words < <(printf '%s' "$text" | tr ';|&<>()=,' ' ')
  for word in "${words[@]}"; do
    base=${word##*/}
    [[ $base == .[A-Za-z]* && $base == *[\*\?\[]* ]] || continue
    for name in "${candidates[@]}"; do
      # shellcheck disable=SC2053  # the right side is meant to be a pattern
      if [[ $name == $base ]]; then
        hits+=("$base")
        break
      fi
    done
  done
fi

if ((${#hits[@]} > 0)); then
  {
    echo "Blocked: this call points at a secret file: $(printf '%s\n' "${hits[@]}" | sort -u | tr '\n' ' ')"
    echo "Claude does not read or edit these files. Ask the user to run it themselves if it is needed."
  } >&2
  exit 2
fi
exit 0
