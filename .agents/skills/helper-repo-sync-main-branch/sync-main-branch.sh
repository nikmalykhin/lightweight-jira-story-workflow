#!/usr/bin/env bash
set -u

repo_id="${1:-}"

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
workflow_root="$(cd "${script_dir}/../../.." && pwd)"
repos_file="${workflow_root}/repos.md"
env_file="${workflow_root}/.env"

result="Target repository sync incomplete"
reason=""
repository_name=""
repository_root=""
remote_origin=""
remote_identity="unknown"
local_checkout_env=""
default_branch=""
start_branch=""
current_branch=""
upstream=""
ahead=""
behind=""
working_tree="unknown"
action="none"
exit_code=1

emit() {
  printf 'result=%s\n' "${result}"
  printf 'reason=%s\n' "${reason}"
  printf 'repo_id=%s\n' "${repo_id}"
  printf 'repository_name=%s\n' "${repository_name}"
  printf 'repository_root=%s\n' "${repository_root}"
  printf 'default_branch=%s\n' "${default_branch}"
  printf 'start_branch=%s\n' "${start_branch}"
  printf 'current_branch=%s\n' "${current_branch}"
  printf 'upstream=%s\n' "${upstream}"
  printf 'ahead=%s\n' "${ahead}"
  printf 'behind=%s\n' "${behind}"
  printf 'working_tree=%s\n' "${working_tree}"
  printf 'remote_origin=%s\n' "${remote_origin}"
  printf 'remote_identity=%s\n' "${remote_identity}"
  printf 'local_checkout_env=%s\n' "${local_checkout_env}"
  printf 'action=%s\n' "${action}"
  exit "${exit_code}"
}

trim() {
  local value="$1"
  value="${value#"${value%%[![:space:]]*}"}"
  value="${value%"${value##*[![:space:]]}"}"
  printf '%s\n' "${value}"
}

get_repo_field() {
  local field="$1"
  awk -v heading="## ${repo_id}" -v field="${field}" '
    $0 == heading { in_section = 1; next }
    in_section && /^## / { exit }
    in_section {
      prefix = field ": "
      if (index($0, prefix) == 1) {
        print substr($0, length(prefix) + 1)
        exit
      }
    }
  ' "${repos_file}"
}

get_env_value() {
  local key="$1"
  awk -v key="${key}" '
    function trim_value(s) {
      sub(/^[ \t\r\n]+/, "", s)
      sub(/[ \t\r\n]+$/, "", s)
      return s
    }
    /^[ \t]*#/ || /^[ \t]*$/ { next }
    {
      line = $0
      sub(/^[ \t]+/, "", line)
      if (index(line, key "=") == 1) {
        value = substr(line, length(key) + 2)
        value = trim_value(value)
        if (substr(value, 1, 1) != "\"" && substr(value, 1, 1) != "'\''") {
          sub(/[ \t]+#.*/, "", value)
          value = trim_value(value)
        }
        if ((substr(value, 1, 1) == "\"" && substr(value, length(value), 1) == "\"") ||
            (substr(value, 1, 1) == "'\''" && substr(value, length(value), 1) == "'\''")) {
          value = substr(value, 2, length(value) - 2)
        }
        print value
        exit
      }
    }
  ' "${env_file}"
}

expand_checkout_path() {
  local path="$1"
  case "${path}" in
    "~")
      printf '%s\n' "${HOME}"
      ;;
    "~/"*)
      printf '%s/%s\n' "${HOME}" "${path#~/}"
      ;;
    *)
      printf '%s\n' "${path}"
      ;;
  esac
}

normalize_path() {
  local path="$1"
  case "${path}" in
    "${HOME}")
      printf '~\n'
      ;;
    "${HOME}/"*)
      printf '~/%s\n' "${path#"${HOME}/"}"
      ;;
    *)
      printf '%s\n' "${path}"
      ;;
  esac
}

remote_slug() {
  local remote="$1"
  remote="${remote%.git}"
  case "${remote}" in
    git@*:*)
      remote="${remote#*:}"
      ;;
    ssh://*)
      remote="${remote#ssh://}"
      remote="${remote#*@}"
      remote="${remote#*/}"
      ;;
    https://*|http://*)
      remote="${remote#https://}"
      remote="${remote#http://}"
      remote="${remote#*/}"
      ;;
  esac
  printf '%s\n' "${remote}"
}

refresh_counts() {
  upstream="$(git -C "${git_root}" rev-parse --abbrev-ref --symbolic-full-name '@{upstream}' 2>/dev/null)"
  ahead=""
  behind=""
  if [[ -n "${upstream}" ]]; then
    counts="$(git -C "${git_root}" rev-list --left-right --count 'HEAD...@{upstream}' 2>/dev/null)"
    read -r ahead behind <<< "${counts}"
  fi
}

refresh_working_tree() {
  status_short="$(git -C "${git_root}" status --short 2>/dev/null)"
  if [[ -z "${status_short}" ]]; then
    working_tree="clean"
  else
    working_tree="dirty"
  fi
}

if [[ -z "${repo_id}" ]]; then
  reason="missing-repo-id"
  emit
fi

if [[ ! -f "${repos_file}" ]]; then
  reason="missing-repos-file"
  emit
fi

repository_name="$(get_repo_field "Repository name")"
remote_origin="$(get_repo_field "Remote origin")"
local_checkout_env="$(get_repo_field "Local checkout env")"
default_branch="$(get_repo_field "Default branch")"

if [[ -z "${repository_name}" || -z "${remote_origin}" || -z "${local_checkout_env}" ]]; then
  reason="missing-repo-config"
  emit
fi

if [[ -z "${default_branch}" ]]; then
  default_branch="main"
fi

if [[ ! -f "${env_file}" ]]; then
  reason="missing-env-file"
  emit
fi

checkout_value="$(get_env_value "${local_checkout_env}")"
checkout_value="$(trim "${checkout_value}")"

if [[ -z "${checkout_value}" ]]; then
  reason="missing-local-checkout-path"
  emit
fi

checkout_path="$(expand_checkout_path "${checkout_value}")"

if [[ ! -d "${checkout_path}" ]]; then
  reason="local-checkout-path-not-found"
  emit
fi

git_root="$(git -C "${checkout_path}" rev-parse --show-toplevel 2>/dev/null)"
if [[ -z "${git_root}" ]]; then
  result="Target repository sync incomplete"
  reason="not-inside-git-repository"
  emit
fi

repository_root="$(normalize_path "${git_root}")"

local_remote="$(git -C "${git_root}" remote get-url origin 2>/dev/null)"
if [[ -z "${local_remote}" ]]; then
  result="Target repository sync conflict"
  reason="missing-origin-remote"
  remote_identity="missing"
  emit
fi

expected_slug="$(remote_slug "${remote_origin}")"
actual_slug="$(remote_slug "${local_remote}")"
if [[ "${expected_slug}" != "${actual_slug}" ]]; then
  result="Target repository sync conflict"
  reason="remote-origin-mismatch"
  remote_identity="mismatched"
  emit
fi
remote_identity="matched"

start_branch="$(git -C "${git_root}" branch --show-current 2>/dev/null)"

refresh_working_tree
if [[ "${working_tree}" != "clean" ]]; then
  result="Target repository sync not ready"
  reason="dirty-working-tree"
  emit
fi

if ! git -C "${git_root}" fetch origin >/dev/null 2>&1; then
  result="Target repository sync failed"
  reason="fetch-origin-failed"
  emit
fi

if ! git -C "${git_root}" switch "${default_branch}" >/dev/null 2>&1; then
  result="Target repository sync failed"
  reason="switch-default-branch-failed"
  emit
fi
action="switched-to-default-branch"

current_branch="$(git -C "${git_root}" branch --show-current 2>/dev/null)"
if [[ "${current_branch}" != "${default_branch}" ]]; then
  result="Target repository sync failed"
  reason="not-on-default-branch-after-switch"
  emit
fi

refresh_working_tree
if [[ "${working_tree}" != "clean" ]]; then
  result="Target repository sync not ready"
  reason="dirty-working-tree-after-switch"
  emit
fi

refresh_counts
if [[ -z "${upstream}" ]]; then
  result="Target repository sync not ready"
  reason="missing-upstream"
  emit
fi

if [[ "${upstream}" != "origin/${default_branch}" ]]; then
  result="Target repository sync not ready"
  reason="unexpected-upstream"
  emit
fi

if [[ -z "${ahead}" || -z "${behind}" ]]; then
  result="Target repository sync not ready"
  reason="unknown-ahead-behind"
  emit
fi

if [[ "${ahead}" != "0" ]]; then
  result="Target repository sync not ready"
  reason="default-branch-ahead-or-diverged"
  emit
fi

if [[ "${behind}" != "0" ]]; then
  if ! git -C "${git_root}" pull --ff-only >/dev/null 2>&1; then
    result="Target repository sync failed"
    reason="pull-ff-only-failed"
    emit
  fi
  action="fast-forward-pulled"
elif [[ "${action}" == "switched-to-default-branch" ]]; then
  action="already-up-to-date"
fi

current_branch="$(git -C "${git_root}" branch --show-current 2>/dev/null)"
refresh_working_tree
refresh_counts

if [[ "${current_branch}" != "${default_branch}" ]]; then
  result="Target repository sync failed"
  reason="final-branch-not-default"
elif [[ "${working_tree}" != "clean" ]]; then
  result="Target repository sync failed"
  reason="final-working-tree-dirty"
elif [[ "${ahead}" != "0" || "${behind}" != "0" ]]; then
  result="Target repository sync failed"
  reason="final-branch-not-up-to-date"
else
  result="Target repository sync confirmed"
  reason="confirmed"
  exit_code=0
fi

emit
