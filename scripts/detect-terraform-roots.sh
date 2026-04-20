#!/usr/bin/env bash
set -euo pipefail

repo_root="$(git rev-parse --show-toplevel)"
cd "$repo_root"

ACTIVE_ROOTS=(
  "terraform/common/acm/prod"
  "terraform/common/cloudfront"
  "terraform/common/ecs/dev"
  "terraform/common/ecs/prod"
  "terraform/common/iam/prod"
  "terraform/common/network/dev"
  "terraform/common/network/prod"
  "terraform/my-project-api/dev"
  "terraform/my-project-api/prod"
  "terraform/my-project-web-frontend/dev"
)

declare -A ACTIVE_ROOT_LOOKUP=()
declare -A KNOWN_NODES=()
declare -A MODULE_LOOKUP=()
declare -A REVERSE_DEPS=()
declare -A SELECTED_ROOTS=()

for root in "${ACTIVE_ROOTS[@]}"; do
  ACTIVE_ROOT_LOOKUP["$root"]=1
  KNOWN_NODES["$root"]=1
done

mapfile -t module_dirs < <(
  find terraform/modules -type f \( -name '*.tf' -o -name '.terraform.lock.hcl' \) 2>/dev/null \
    | sed 's#/[^/]*$##' \
    | sort -u
)

for module_dir in "${module_dirs[@]}"; do
  MODULE_LOOKUP["$module_dir"]=1
  KNOWN_NODES["$module_dir"]=1
done

add_reverse_dependency() {
  local dependency="$1"
  local consumer="$2"

  REVERSE_DEPS["$dependency"]+="$consumer"$'\n'
}

collect_local_dependencies() {
  local node="$1"
  local line source dep_abs dep_rel

  while IFS= read -r line; do
    source="${line#*\"}"
    source="${source%%\"*}"

    case "$source" in
      ./*|../*)
        dep_abs="$(realpath -m "$repo_root/$node/$source")"
        dep_rel="${dep_abs#"$repo_root"/}"

        if [[ "$dep_rel" == terraform/modules/* ]]; then
          MODULE_LOOKUP["$dep_rel"]=1
          KNOWN_NODES["$dep_rel"]=1
        fi

        if [[ -n "${KNOWN_NODES[$dep_rel]:-}" ]]; then
          add_reverse_dependency "$dep_rel" "$node"
        fi
        ;;
    esac
  done < <(grep -RhoE 'source[[:space:]]*=[[:space:]]*"[^"]+"' "$node" --include='*.tf' | sort -u || true)
}

for root in "${ACTIVE_ROOTS[@]}"; do
  collect_local_dependencies "$root"
done

for module_dir in "${module_dirs[@]}"; do
  collect_local_dependencies "$module_dir"
done

is_ignored_change() {
  local path="$1"

  case "$path" in
    *.md|*/.terraform/*)
      return 0
      ;;
    *)
      return 1
      ;;
  esac
}

trim_whitespace() {
  local value="$1"

  value="${value#"${value%%[![:space:]]*}"}"
  value="${value%"${value##*[![:space:]]}"}"

  printf '%s' "$value"
}

normalize_root() {
  local root="$1"

  root="$(trim_whitespace "$root")"
  root="${root#./}"
  root="${root%/}"

  printf '%s' "$root"
}

select_root() {
  local root="$1"

  root="$(normalize_root "$root")"

  if [[ -z "${ACTIVE_ROOT_LOOKUP[$root]:-}" ]]; then
    echo "Unsupported Terraform root: $root" >&2
    exit 1
  fi

  SELECTED_ROOTS["$root"]=1
}

select_manual_roots() {
  local allow_all_selection default_to_all manual_root_value raw_value root

  allow_all_selection="${ALLOW_ALL_SELECTION:-1}"
  default_to_all="${DEFAULT_TO_ALL_ON_EMPTY:-1}"

  manual_root_value="${MANUAL_ROOT:-}"
  if [[ "$manual_root_value" == "all" && "$allow_all_selection" != "1" ]]; then
    echo "Selecting all Terraform roots is not allowed for this workflow." >&2
    exit 1
  fi

  if [[ -n "$manual_root_value" && "$manual_root_value" != "all" && "$manual_root_value" != "none" ]]; then
    select_root "$manual_root_value"
  fi

  raw_value="${TYPED_ROOTS:-${MANUAL_ROOTS:-}}"
  if [[ -n "$raw_value" ]]; then
    while IFS= read -r root || [[ -n "$root" ]]; do
      select_root "$root"
    done < <(printf '%s\n' "$raw_value" | tr ',\r' '\n\n')
  fi

  if ((${#SELECTED_ROOTS[@]} == 0)); then
    if [[ "$manual_root_value" == "all" || "$default_to_all" == "1" ]]; then
      for root in "${ACTIVE_ROOTS[@]}"; do
        SELECTED_ROOTS["$root"]=1
      done
    else
      echo "No Terraform root selected. Choose a root in the UI or provide typed_roots." >&2
      exit 1
    fi
  fi
}

collect_changed_paths() {
  local base_sha head_sha

  if [[ -n "${CHANGED_FILES:-}" ]]; then
    printf '%s\n' "$CHANGED_FILES"
    return
  fi

  if [[ "${GITHUB_EVENT_NAME:-}" == "workflow_dispatch" ]]; then
    return
  fi

  base_sha="${PR_BASE_SHA:-${1:-}}"
  head_sha="${PR_HEAD_SHA:-${2:-}}"

  if [[ -z "$base_sha" || -z "$head_sha" ]]; then
    echo "PR_BASE_SHA and PR_HEAD_SHA are required for pull_request events" >&2
    exit 1
  fi

  git diff --name-status --find-renames --find-copies "$base_sha" "$head_sha" -- terraform \
    | while IFS=$'\t' read -r _status first_path second_path; do
        if [[ -n "${first_path:-}" ]]; then
          printf '%s\n' "$first_path"
        fi

        if [[ -n "${second_path:-}" ]]; then
          printf '%s\n' "$second_path"
        fi
      done
}

mark_module_dependents() {
  local start_module="$1"
  local current consumer
  local -a queue=("$start_module")
  declare -A visited=()

  visited["$start_module"]=1

  while ((${#queue[@]} > 0)); do
    current="${queue[0]}"
    queue=("${queue[@]:1}")

    while IFS= read -r consumer; do
      [[ -n "$consumer" ]] || continue

      if [[ -n "${ACTIVE_ROOT_LOOKUP[$consumer]:-}" ]]; then
        SELECTED_ROOTS["$consumer"]=1
      fi

      if [[ -z "${visited[$consumer]:-}" ]]; then
        visited["$consumer"]=1
        queue+=("$consumer")
      fi
    done <<< "${REVERSE_DEPS[$current]:-}"
  done
}

if [[ "${GITHUB_EVENT_NAME:-}" == "workflow_dispatch" && -z "${CHANGED_FILES:-}" ]]; then
  select_manual_roots
else
  while IFS= read -r changed_path; do
    [[ -n "$changed_path" ]] || continue
    [[ "$changed_path" == terraform/* ]] || continue
    is_ignored_change "$changed_path" && continue

    for root in "${ACTIVE_ROOTS[@]}"; do
      if [[ "$changed_path" == "$root/"* ]]; then
        SELECTED_ROOTS["$root"]=1
        continue 2
      fi
    done

    for module_dir in "${!MODULE_LOOKUP[@]}"; do
      if [[ "$changed_path" == "$module_dir/"* ]]; then
        mark_module_dependents "$module_dir"
        continue 2
      fi
    done
  done < <(collect_changed_paths "$@")
fi

ordered_roots=()
for root in "${ACTIVE_ROOTS[@]}"; do
  if [[ -n "${SELECTED_ROOTS[$root]:-}" ]]; then
    ordered_roots+=("$root")
  fi
done

count="${#ordered_roots[@]}"

if ((count > 0)); then
  matrix="$(printf '%s\n' "${ordered_roots[@]}" | jq -Rcs 'split("\n")[:-1] | {include: map({root: .})}')"
  roots="$(printf '%s\n' "${ordered_roots[@]}" | paste -sd ',' - | sed 's/,/, /g')"
else
  matrix='{"include":[]}'
  roots=''
fi

if [[ -n "${GITHUB_OUTPUT:-}" ]]; then
  {
    echo "count=$count"
    echo "roots=$roots"
    echo "matrix=$matrix"
  } >> "$GITHUB_OUTPUT"
else
  printf 'count=%s\n' "$count"
  printf 'roots=%s\n' "$roots"
  printf 'matrix=%s\n' "$matrix"
fi
