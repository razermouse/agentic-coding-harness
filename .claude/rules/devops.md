# Git and delivery rules

## Branches

- `main` is protected: never commit or edit files on it. The
  `pre-branch-guard` hook blocks writes there
  ([`HOOKS.md`](../HOOKS.md); protected branches are listed in
  `.claude/hooks/config.sh`).
- One branch per unit of work: `<type>/<slug>`, where `<type>` is one of
  `feat`, `fix`, `chore`, `docs`, `content`, `refactor`. One task = one
  branch = one PR.
- If you're on a protected branch, stop and ask {{OWNER}} which base to
  branch from.
- A new, unrelated thread of work discovered mid-session gets its own branch.
  A side-finding of the current task's own work stays on the current branch.
- **Never delete a branch**, local or remote, and never pass
  `--delete-branch` to `gh pr merge`. Branches stay available for review
  and for anyone else who needs them.

## Commits

- Conventional Commits: `<type>(<scope>): <description>`. Types: `feat`,
  `fix`, `chore`, `docs`, `refactor`, `test`, `perf`, `ci`.
- One logical change per commit, each with a message that explains why.
- Never commit until {{OWNER}} has approved the change. Summarize the diff
  and wait.
- Never use `--no-verify`. If a hook fails, fix the cause.
- Spec-driven law: a doc change that a code change depends on is committed
  first.

## Pull requests and merging

- Push and open PRs through `/ship-task`, which checks for a passing review
  first. Don't hand-run the push → PR sequence.
- Open a PR only when {{OWNER}} asks for one.
- **Never merge** into `main` (or any protected branch) without {{OWNER}}'s
  explicit approval for that merge.
- PR description: what changed, why, how it was verified (paste the command
  output), and the review verdicts. Anything touching CI, headers or
  dependencies also states the security reasoning.
- No force-push. Roll forward with a revert commit if a bad merge lands.

## Deploys

<!-- Describe how this project deploys. Example for Vercel:
- Every pushed branch gets a Vercel preview URL; include it when asking for
  review of visual work.
- A merge to `main` deploys production. Treat the production URL as
  protected: no `vercel --prod` without explicit approval. -->
