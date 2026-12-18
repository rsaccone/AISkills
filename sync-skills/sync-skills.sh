#!/bin/sh

set -eu

error() {
    printf 'Error: %s\n' "$*" >&2
    exit 1
}

command -v gh >/dev/null 2>&1 ||
    error "gh is required. Install GitHub CLI, then run this skill again."

command -v git >/dev/null 2>&1 ||
    error "git is required to determine the repository from the current clone."

[ -n "${HOME:-}" ] ||
    error "HOME is not set; it is required to determine the Xcode skills destination."

if ! gh auth status; then
    error "GitHub CLI is not authenticated. Run 'gh auth login' and try again."
fi

origin_url=$(git remote get-url origin 2>/dev/null) ||
    error "No 'origin' remote was found. Run this skill from inside an AISkills clone with an origin remote."

case "$origin_url" in
    *://*)
        origin_path=${origin_url#*://}
        origin_path=${origin_path#*/}
        ;;
    *:*)
        origin_path=${origin_url#*:}
        ;;
    *)
        origin_path=$origin_url
        ;;
esac

origin_path=${origin_path%/}
origin_path=${origin_path%.git}

case "$origin_path" in
    */*/*)
        error "Could not determine OWNER/REPO from origin '$origin_url'. Use a GitHub origin with an owner and repository."
        ;;
    */*)
        owner=${origin_path%%/*}
        repository_name=${origin_path#*/}
        ;;
    *)
        error "Could not determine OWNER/REPO from origin '$origin_url'."
        ;;
esac

[ -n "$owner" ] && [ -n "$repository_name" ] ||
    error "Could not determine OWNER/REPO from origin '$origin_url'."

repository="$owner/$repository_name"
xcode_root="$HOME/Library/Developer/Xcode/CodingAssistant"
xcode_copilot_skills_dir="$xcode_root/copilot/.copilot/skills"
xcode_claude_skills_dir="$xcode_root/ClaudeAgentConfig/skills"
xcode_codex_skills_dir="$xcode_root/codex/skills"

printf 'Installing all skills from %s for GitHub Copilot...\n' "$repository"
gh skill install "$repository" --all --force --agent github-copilot --scope user

printf 'Installing all skills from %s for Claude Code...\n' "$repository"
gh skill install "$repository" --all --force --agent claude-code --scope user

printf 'Installing all skills from %s for Codex...\n' "$repository"
gh skill install "$repository" --all --force --agent codex --scope user

printf 'Installing all skills from %s for Xcode Copilot...\n' "$repository"
mkdir -p "$xcode_copilot_skills_dir"
gh skill install --dir "$xcode_copilot_skills_dir" "$repository" --all --force

printf 'Installing all skills from %s for Xcode Claude...\n' "$repository"
mkdir -p "$xcode_claude_skills_dir"
gh skill install --dir "$xcode_claude_skills_dir" "$repository" --all --force

printf 'Installing all skills from %s for Xcode Codex...\n' "$repository"
mkdir -p "$xcode_codex_skills_dir"
gh skill install --dir "$xcode_codex_skills_dir" "$repository" --all --force

printf 'Synchronized all skills from %s to Copilot, Claude Code, and Codex.\n' "$repository"
