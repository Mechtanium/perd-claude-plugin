# Forking and pushing with the GitHub connector

The GitHub connector signs in as the user, so the fork and the commit belong to their account. Tool names below are those of GitHub's MCP server and may carry a prefix such as `github`.

## Fork

1. Call `fork_repository` with the original's `owner` and `repo`. Leave `organization` out, so the fork lands in the signed-in account, unless the user named an organization.
2. GitHub creates forks in the background. Call `get_file_contents` on the fork's root (`owner` = the user's login) every few seconds until it answers, for up to two minutes.
3. If the user already has a fork of this repository, GitHub returns it. Use it, and do not overwrite a `perd` branch on it that holds someone else's commits: ask the user first.
4. Check that the fork holds the pinned commit: `list_commits` on the fork with `sha` set to the pinned commit, or `get_commit`. A fork copies the default branch as it is now, so if the original moved after step 2, compare the files you changed between the two commits. Re-pin to the newer commit and repeat the tests if any of them changed.

## Branch

Call `create_branch` with `branch` `perd` and `from_branch` the fork's default branch. If `perd` already exists from an earlier run of this skill, push to it again.

## Push

Call `push_files` once with:

- `owner` the user's login, `repo` the fork, `branch` `perd`
- `files`: every new or changed file, each as `{"path", "content"}` with the full text
- `message`: `Rework OWNER/REPO into a PERD workflow`, a blank line, and the summary

`push_files` writes whole files and cannot delete or rename. That is why the rework copies the original README to `docs/` and writes a new `README.md` in its place, instead of moving it.

Read the new commit SHA from the answer, or from `list_commits` on `perd` with `perPage: 1`. Publish with that SHA.

## Do not

- push to the fork's default branch
- push to the original repository or open a pull request on it
- change repository settings, secrets or Actions
- fork or push any repository the user did not confirm
