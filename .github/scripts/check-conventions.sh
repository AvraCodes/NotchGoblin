#!/usr/bin/env bash
# House-rule checks for a pull request (run by .github/workflows/conventions.yml).
#
# Big picture: for the commits between BASE_SHA and HEAD_SHA, check four rules from
# CLAUDE.md that a machine can check:
#   1. Every commit message is a conventional commit: "type(scope): what changed".
#   2. docs/STATUS.md is updated in every PR (CLAUDE.md rule 11), unless labelled skip-status.
#   3. No secret or signing material is added (CLAUDE.md rule 12).
#   4. No imitated Liquid Glass in App/ (ADR-0003): no Material, .blur( or NSVisualEffectView.
# Each failure prints a plain message saying how to fix it. Exit code 1 = at least one failed.
#
# Inputs (environment): BASE_SHA, HEAD_SHA, PR_AUTHOR, PR_LABELS (comma-separated).

set -uo pipefail

failed=0
fail() { echo "::error::$1"; failed=1; }

if [ -z "${BASE_SHA:-}" ]; then
  echo "No base commit to compare against; skipping."
  exit 0
fi

# Compare against the point where this branch left its base, not the base's latest commit.
merge_base=$(git merge-base "$BASE_SHA" "$HEAD_SHA")
changed_files=$(git diff --name-only --diff-filter=AMR "$merge_base" "$HEAD_SHA")

# --- 1. Conventional commit messages (merge commits are made by git, so skipped) -----------
pattern='^(feat|fix|docs|test|refactor|chore|ci|perf|build|revert|spike)(\([a-z0-9-]+\))?!?: .+'
while IFS= read -r line; do
  [ -z "$line" ] && continue
  sha=${line%% *}
  subject=${line#* }
  if ! [[ "$subject" =~ $pattern ]]; then
    fail "Commit ${sha:0:7} \"$subject\" is not a conventional commit. Use: type(scope): what changed (docs/06-process/WORKFLOW.md)."
  fi
done < <(git log --no-merges --format='%H %s' "$merge_base..$HEAD_SHA")

# --- 2. STATUS.md updated (Dependabot and 'skip-status' PRs are exempt) --------------------
if [ "${PR_AUTHOR:-}" != "dependabot[bot]" ] && [[ ",${PR_LABELS:-}," != *",skip-status,"* ]]; then
  if ! grep -qx 'docs/STATUS.md' <<<"$changed_files"; then
    fail "docs/STATUS.md was not updated. Every PR updates the status board, or add the 'skip-status' label for a tiny fix."
  fi
fi

# --- 3. No secrets or signing material -----------------------------------------------------
# Checked across EVERY commit in the PR, not just the net diff: a key added in one commit
# and deleted in the next still lives in the branch history on GitHub.
added_files=$(git log --format= --name-only --diff-filter=A "$merge_base..$HEAD_SHA" | sort -u)
secret_files=$(grep -iE '(^|/)(\.env(\..+)?|\.dev\.vars|id_rsa|id_ed25519|id_ecdsa)$|\.(p8|p12|pfx|pem|key|cer|jks|keychain|keychain-db|mobileprovision|provisionprofile)$' <<<"$added_files" \
  | grep -viE '(^|/)\.env\.example$' || true)
if [ -n "$secret_files" ]; then
  fail "Secret or signing files must never be committed (even if deleted later): $(tr '\n' ' ' <<<"$secret_files")"
fi
# Secret-looking content in any added line of any commit: PEM/OpenSSH private keys, a
# base64 PKCS8 Ed25519 key, a JWK private part, live payment keys and GitHub tokens.
secret_pattern='-----BEGIN [A-Z ]*PRIVATE KEY-----|MC4CAQAwBQYDK2Vw|"d"[[:space:]]*:[[:space:]]*"[A-Za-z0-9_-]{20,}"|sk_live_[A-Za-z0-9]{10,}|rzp_live_[A-Za-z0-9]{10,}|gh[pousr]_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,}'
if git log -p --format= "$merge_base..$HEAD_SHA" | grep -E '^\+' | grep -qE -- "$secret_pattern"; then
  fail "Something that looks like a private key or live API token was added in this PR's history. Remove it, rewrite the branch before merging, and rotate the secret."
fi

# --- 4. Native glass only: no imitations in the app ----------------------------------------
swift_files=$(grep -E '^App/.*\.swift$' <<<"$changed_files" || true)
if [ -n "$swift_files" ]; then
  # shellcheck disable=SC2086
  hits=$(git diff "$merge_base" "$HEAD_SHA" -- $swift_files | grep -E '^\+' \
    | grep -nE '\.(ultraThin|thin|regular|thick|ultraThick|bar)Material|\.blur\(|NSVisualEffectView' || true)
  if [ -n "$hits" ]; then
    fail "Imitated glass found in App/ (ADR-0003: use .glassEffect / NSGlassEffectView only): $hits"
  fi
fi

if [ "$failed" -eq 0 ]; then
  echo "All convention checks passed."
fi
exit "$failed"
