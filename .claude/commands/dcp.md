# /dcp — Document, Commit, Push

This command performs three steps in sequence:

## Step 1: Save Documentation
- Generate or update a `DOCS.md` file in the project root that documents the current project structure, all modules, their responsibilities, and how they connect.
- Include: project overview, file tree, module descriptions (server, client, shared), weapon system, NPC system, round lifecycle, controls, and setup instructions.

## Step 2: Commit
- Stage all changes (new files, modified files, documentation).
- Create a descriptive git commit summarizing what changed since the last commit.
- Follow conventional commit style.
- Include `Co-Authored-By: Claude Opus 4.6 <noreply@anthropic.com>` in the commit message.

## Step 3: Push to GitHub
- Push the current branch to the remote origin.
- If no remote is configured, inform the user and skip the push.
- If the branch has no upstream, use `git push -u origin <branch>`.
