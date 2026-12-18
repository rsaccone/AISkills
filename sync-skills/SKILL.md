---
name: sync-skills
description: Synchronize the skills in the current AISkills clone to GitHub Copilot, Claude Code, and Codex, including their Xcode agent skill directories.
---

# Sync Skills

Invoke this skill when the user wants to refresh or synchronize the skills from the current AISkills clone after adding, removing, or updating a skill.

Run this skill from inside the AISkills clone. Resolve the directory containing this `SKILL.md` as the skill directory, keep the current working directory inside the clone, and execute the sibling script:

```sh
"$SKILL_DIR/sync-skills.sh"
```

Do not copy the installation commands into another script or repeat them directly. The sibling script:

- derives `OWNER/REPO` from the current clone's `origin` remote
- validates that `gh` is installed and authenticated
- runs `gh skill install` with `--all --force` at user scope for the Copilot app/CLI, Claude Code, and Codex app/CLI destinations
- runs `gh skill install --dir` with the same options for the Copilot, Claude, and Codex Xcode agent destinations

Report the script's output to the user. If it fails, preserve the actionable error and do not attempt an alternate installation method that duplicates the canonical repository content.
