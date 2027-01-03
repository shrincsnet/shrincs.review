#!/usr/bin/env bash
# Custodial protocol signing (ADR 0028). Run by the operator ONLY after the owner has explicitly said
# "sign <version>". Fetches both custodial secrets from AWS SSM Parameter Store into a private tmpfs directory, runs
# `bun run sign-protocol <version> --key <tmpfs path>` with git set (for this process only) to SSH-sign the tag with
# the custodial key and to verify it with the repo's protocol/allowed_signers, then shreds the files.
#
#   scripts/maintainer/sign-protocol-custodial.sh <version> [--dry-run] [--accept-text-key-mismatch] [--pat] [--merge]
#
#   --dry-run   fetches NOTHING from AWS; uses empty placeholder files and runs sign-protocol --dry-run.
#   --accept-text-key-mismatch
#               sign even though the version's text names a different minisign key ID (see below). Owner decision only.
#   --pat       use a fine-grained GitHub token for this run only, from GH_TOKEN or a hidden prompt. Any stored gh
#               login and git credential helper are ignored, and the token is never written to disk or argv.
#               Needs Contents and Pull requests read and write on the repository.
#   --merge     implies --pat. After signing and shredding the keys, wait for the `ci` workflow on the signature PR
#               and, once the operator confirms, squash-merge that commit with --admin. Also needs Actions read.
#
# Guards: refuses under CI (CI / GITHUB_ACTIONS set) and when the working directory is not a tmpfs; refuses when the
# protocol text of <version> names a minisign key ID other than the current one in protocol/signing-keys.json (a
# custodial signature would contradict the text it signs). 0.3.0 was amended to name EB9481D5488883E6 (ADR 0028).
# Never prints key material: secrets go from `aws` stdout straight to 0600 files; only paths and parameter names are
# logged. Every SSM read is logged by CloudTrail.
#
# Env: AWS_REGION (default us-east-1), SIGN_TMPFS (default $XDG_RUNTIME_DIR, else /dev/shm),
#      SSM_MINISIGN (default /shrincs/protocol-signing/minisign-secret),
#      SSM_TAG_SSH (default /shrincs/protocol-signing/tag-ssh-secret), GH_TOKEN (with --pat or --merge).
# Exit: 0 ok, 1 failed, 2 usage, 3 refused (CI), 4 precondition.
set +x
set -euo pipefail
umask 077

usage() { echo "usage: scripts/maintainer/sign-protocol-custodial.sh <version> [--dry-run] [--accept-text-key-mismatch] [--pat] [--merge]" >&2; exit 2; }
say() { echo "sign-protocol-custodial: $*" >&2; }

for name in CI GITHUB_ACTIONS; do
  if [ -n "${!name:-}" ]; then say "refusing to run: $name is set. Custodial signing runs on the operator's machine, never on CI."; exit 3; fi
done

version="" dry=0 accept_mismatch=0 pat=0 merge=0
for a in "$@"; do
  case "$a" in
    --dry-run) dry=1 ;;
    --accept-text-key-mismatch) accept_mismatch=1 ;;
    --pat) pat=1 ;;
    --merge) pat=1 merge=1 ;;
    -*) usage ;;
    *) [ -z "$version" ] || usage; version="$a" ;;
  esac
done
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || usage

repo="$(cd "$(dirname "$0")/../.." && pwd)"
region="${AWS_REGION:-us-east-1}"
p_minisign="${SSM_MINISIGN:-/shrincs/protocol-signing/minisign-secret}"
p_ssh="${SSM_TAG_SSH:-/shrincs/protocol-signing/tag-ssh-secret}"
allowed="$repo/protocol/allowed_signers"

for tool in aws minisign git shred bun; do
  command -v "$tool" >/dev/null 2>&1 || { say "missing tool: $tool"; exit 4; }
done
[ -f "$allowed" ] || { say "missing $allowed"; exit 4; }

base="${SIGN_TMPFS:-${XDG_RUNTIME_DIR:-/dev/shm}}"
[ -d "$base" ] || { say "tmpfs directory $base does not exist (set SIGN_TMPFS)"; exit 4; }
fstype="$(stat -f -c %T "$base" 2>/dev/null || echo unknown)"
case "$fstype" in tmpfs|ramfs) ;; *) say "refusing: $base is $fstype, not tmpfs; secrets must never touch a disk (set SIGN_TMPFS)"; exit 4 ;; esac

dir="$(mktemp -d "$base/shrincs-sign.XXXXXX")"
cleanup() {
  local f
  rm -rf "${dir:?}/gh"
  for f in "$dir"/*; do [ -e "$f" ] && shred -u -z "$f" 2>/dev/null || rm -f "$f"; done
  rmdir "$dir" 2>/dev/null || rm -rf "$dir"
}
trap cleanup EXIT INT TERM HUP

if [ "$pat" = 1 ]; then
  trap 'exit 130' INT TERM HUP
  command -v gh >/dev/null 2>&1 || { say "missing tool: gh"; exit 4; }
  slug=shrincsnet/shrincs.review
  if [ -e "$repo/.git" ]; then
    urls="$(git -C "$repo" remote get-url "${SIGN_REMOTE:-origin}" && git -C "$repo" remote get-url --push --all "${SIGN_REMOTE:-origin}")" || urls=none
    for url in $urls; do
      case "$url" in
        "https://github.com/$slug"|"https://github.com/$slug.git") ;;
        *) say "--pat needs https://github.com/$slug.git as the URL of ${SIGN_REMOTE:-origin}"; exit 4 ;;
      esac
    done
  fi
  perms='contents=write&pull_requests=write'
  [ "$merge" = 0 ] || perms="$perms&actions=read"
  token="${GH_TOKEN:-}"
  unset GITHUB_TOKEN GH_DEBUG DEBUG GIT_ASKPASS SSH_ASKPASS GIT_TRACE GIT_TRACE_CURL GIT_CURL_VERBOSE GIT_TRACE_PACKET \
    GIT_TRACE2 GIT_TRACE2_EVENT GIT_TRACE2_PERF GIT_CONFIG_PARAMETERS
  if [ -z "$token" ]; then
    say "create a fine-grained token limited to $slug: https://github.com/settings/personal-access-tokens/new?name=sign-protocol-$version&target_name=shrincsnet&expires_in=1&$perms"
    read -r -s -p "Fine-grained GitHub token (hidden): " token || true
    echo >&2
  fi
  [[ "$token" =~ ^github_pat_[A-Za-z0-9_]+$ ]] || { say "that is not a fine-grained GitHub token (github_pat_...)"; exit 4; }
  mkdir "$dir/gh"
  export GH_TOKEN="$token" GH_CONFIG_DIR="$dir/gh" GH_REPO="$slug" GH_PROMPT_DISABLED=1 GIT_TERMINAL_PROMPT=0
  unset token
  # An empty helper drops every configured one; the second answers only from this process's environment.
  helper='!f() { [ "$1" = get ] && printf "username=x-access-token\npassword=%s\n" "$GH_TOKEN"; return 0; }; f'
  export GIT_CONFIG_COUNT=2 GIT_CONFIG_KEY_0=credential.helper GIT_CONFIG_VALUE_0= \
    GIT_CONFIG_KEY_1=credential.https://github.com.helper GIT_CONFIG_VALUE_1="$helper"
  [ "$(gh api "repos/$slug" --jq .permissions.admin 2>/dev/null || true)" = true ] ||
    { say "this token is invalid or its owner is not an admin of $slug"; exit 4; }
  # A dry-run push proves write access before any secret is read.
  git -C "$repo" push --dry-run --quiet "${SIGN_REMOTE:-origin}" "HEAD:refs/heads/m/protocol-sign-v${version//./-}-preflight" >/dev/null 2>&1 ||
    { say "this token cannot push to $slug (needs access to it and Contents read and write)"; exit 4; }
  if [ "$merge" = 1 ]; then
    gh api "repos/$slug/actions/runs?per_page=1" >/dev/null || { say "this token cannot read Actions runs on $slug"; exit 4; }
  fi
fi

# The text being signed must not name a different key than the one signing it.
# In a git checkout, read from origin/main (matching sign-protocol) instead of a potentially stale working tree.
if [ -e "$repo/.git" ]; then
  remote="${SIGN_REMOTE:-origin}"
  base_ref="${SIGN_BASE:-main}"
  ref="$remote/$base_ref"
  if [ "$dry" = 0 ]; then
    git -C "$repo" fetch --quiet "$remote" "$base_ref" || { say "failed to fetch $ref"; exit 4; }
  else
    say "[dry-run] reading $ref without fetching; it may be stale"
  fi
  text_content="$(git -C "$repo" show "$ref:protocol/versions/protocol-v$version.txt" 2>/dev/null || git -C "$repo" show "$ref:protocol/protocol.txt" 2>/dev/null || true)"
  [ -n "$text_content" ] || { say "no protocol text for $version at $ref (protocol/versions/protocol-v$version.txt or protocol/protocol.txt)"; exit 4; }
  keys_content="$(git -C "$repo" show "$ref:protocol/signing-keys.json" 2>/dev/null || true)"
  [ -n "$keys_content" ] || { say "missing protocol/signing-keys.json at $ref"; exit 4; }
else
  text="$repo/protocol/versions/protocol-v$version.txt"
  [ -f "$text" ] || text="$repo/protocol/protocol.txt"
  [ -f "$text" ] || { say "no protocol text for $version (protocol/versions/protocol-v$version.txt or protocol/protocol.txt)"; exit 4; }
  text_content="$(cat "$text")"
  [ -f "$repo/protocol/signing-keys.json" ] || { say "missing protocol/signing-keys.json"; exit 4; }
  keys_content="$(cat "$repo/protocol/signing-keys.json")"
fi
grep -q "^Version: $version\$" <<< "$text_content" || { say "no protocol text for $version (protocol/versions/protocol-v$version.txt or protocol/protocol.txt)"; exit 4; }
current_id="$(grep -A2 '"status": "current"' -B4 <<< "$keys_content" | sed -n 's/.*"key_id": "\([0-9A-F]\{16\}\)".*/\1/p' | head -1)"
[ -n "$current_id" ] || { say "no current key in protocol/signing-keys.json"; exit 4; }
named_ids="$(sed -n '1,/^PART 0\./p' <<< "$text_content" | tr '\n' ' ' | grep -oE 'key ID +[0-9A-F]{16}' | grep -oE '[0-9A-F]{16}' | sort -u || true)"
for id in $named_ids; do
  if [ "$id" != "$current_id" ]; then
    if [ "$accept_mismatch" = 1 ]; then say "WARNING: protocol $version names key ID $id; signing with $current_id (--accept-text-key-mismatch)."
    else say "refusing: protocol $version names minisign key ID $id, but the current key is $current_id. Sign this version with the key it names, or release a version whose text names $current_id (owner decision; ADR 0028)."; exit 4; fi
  fi
done

mkey="$dir/minisign.key"
skey="$dir/tag-ssh.key"

if [ "$dry" = 1 ]; then
  say "[dry-run] would fetch $p_minisign and $p_ssh from SSM ($region) into $dir; fetching nothing"
  : > "$mkey"; : > "$skey"
else
  say "fetching $p_minisign and $p_ssh from SSM ($region) into $dir (CloudTrail logs both reads)"
  aws ssm get-parameter --region "$region" --name "$p_minisign" --with-decryption --query Parameter.Value --output text > "$mkey"
  aws ssm get-parameter --region "$region" --name "$p_ssh" --with-decryption --query Parameter.Value --output text > "$skey"
  [ -s "$mkey" ] && [ -s "$skey" ] || { say "an SSM parameter came back empty"; exit 1; }
fi
chmod 600 "$mkey" "$skey"

# Git configuration for this process only (no change to the operator's global config).
export GIT_CONFIG_COUNT=3
export GIT_CONFIG_KEY_0=gpg.format GIT_CONFIG_VALUE_0=ssh
export GIT_CONFIG_KEY_1=user.signingkey GIT_CONFIG_VALUE_1="$skey"
export GIT_CONFIG_KEY_2=gpg.ssh.allowedSignersFile GIT_CONFIG_VALUE_2="$allowed"
if [ "$pat" = 1 ]; then
  export GIT_CONFIG_COUNT=5
  export GIT_CONFIG_KEY_3=credential.helper GIT_CONFIG_VALUE_3=
  export GIT_CONFIG_KEY_4=credential.https://github.com.helper GIT_CONFIG_VALUE_4="$helper"
fi
export SIGN_PROTOCOL_CUSTODIAL=1

args=("$version" --key "$mkey")
[ "$dry" = 1 ] && args+=(--dry-run)
say "running: bun run sign-protocol ${args[*]}"
set +e
(cd "$repo" && bun run sign-protocol "${args[@]}")
rc=$?
set -e
say "shredding $dir"
[ "$merge" = 1 ] && [ "$rc" = 0 ] || exit "$rc"
shred -u -z "$mkey" "$skey"

branch="m/protocol-sign-v${version//./-}"
if [ "$dry" = 1 ]; then say "[dry-run] would wait for ci on the $branch PR and merge it after confirmation"; exit 0; fi
pr="$(gh api "repos/$slug/pulls?state=open&head=shrincsnet:$branch" --jq '.[] | "\(.number) \(.head.sha)"')"
if [ -z "$pr" ]; then
  git -C "$repo" fetch --quiet "${SIGN_REMOTE:-origin}" main
  git -C "$repo" cat-file -e "${SIGN_REMOTE:-origin}/main:protocol/versions/protocol-v$version.txt.minisig" 2>/dev/null ||
    { say "no open $branch PR and no signature on main; not merged"; exit 1; }
  say "the signature for $version is already on main; nothing to merge"; exit 0
fi
read -r num sha <<< "$pr"
files="$(gh api "repos/$slug/pulls/$num/files?per_page=100" --jq '.[].filename')"
[ -n "$files" ] || { say "PR #$num changes no files; not merging"; exit 1; }
while read -r f; do
  case "$f" in
    "protocol/versions/protocol-v$version.txt.minisig"|protocol/protocol.txt.minisig) ;;
    *) say "PR #$num also changes $f; not merging"; exit 1 ;;
  esac
done <<< "$files"

say "waiting for ci on PR #$num ($sha)"
for _ in $(seq 120); do
  ci="$(gh api "repos/$slug/actions/workflows/ci.yml/runs?event=pull_request&head_sha=$sha&per_page=1" \
    --jq '.workflow_runs[0] | if . == null then "missing" elif .status == "completed" then .conclusion else .status end' || echo unknown)"
  case "$ci" in
    success) break ;;
    missing|unknown|queued|in_progress|waiting|pending|requested) sleep "${SIGN_POLL:-20}" ;;
    *) say "ci on PR #$num ended with $ci; not merging. Rerun this command to try again."; exit 1 ;;
  esac
done
[ "$ci" = success ] || { say "ci on PR #$num did not finish; not merging. Rerun this command to keep waiting."; exit 1; }

answer=""
read -r -p "ci passed. Type 'merge' to squash-merge https://github.com/$slug/pull/$num with the admin bypass: " answer || true
[ "$answer" = merge ] || { say "not merged; rerun this command to merge later"; exit 1; }
gh pr merge "$num" -R "$slug" --squash --admin --match-head-commit "$sha"
