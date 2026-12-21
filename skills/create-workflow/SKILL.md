---
name: create-workflow
description: Creates a PERD workflow from a public GitHub repository. Forks it into the user's GitHub account with the GitHub connector, reworks it with workflow.py, a perdlit page, perd.toml and tests, checks its results against a benchmark, and publishes it privately through the PERD MCP server. Use when the user shares a GitHub URL and says "turn this into a PERD workflow", "publish this repo on PERD", "make a workflow from this repository", "port this to PERD" or "create a PERD workflow from this".
---

# Create a PERD workflow

Take one public repository the user names, rework it into a PERD workflow, and publish it privately under the user's own accounts. The `perd` skill's rules apply throughout. The user signs in to GitHub and PERD through connectors, so this skill never handles a key. If a step seems to call for a key, a token or a password, the step is wrong.

Read these before the matching step:

- `references/trust.md` before running anything from the repository
- `references/checks.md` before setting up the environment and testing
- `references/rework-rules.md` and `references/templates.md` before writing the rework
- `references/evidence.md` before calling the rework ready
- `references/github-connector.md` before forking and pushing
- `references/writing-style.md` for the README, the page and docstrings

## 1. Check the connectors

Call PERD `whoami` and GitHub `get_me`. If either tool is missing or answers that sign-in is needed, follow the `perd-setup` skill and come back. This skill needs PERD's `workflows:read` and `workflows:publish` scopes, and the GitHub connector. Note the GitHub login (the fork's owner) and the PERD project to publish into (the personal project unless the user names another).

## 2. Pin the source and confirm once

1. Parse `owner/repo` from the URL. Refuse anything that is not a public `https://github.com/...` repository, and say why.
2. Find the commit to work on: the head of the default branch (`git ls-remote https://github.com/OWNER/REPO HEAD`, or GitHub `list_commits` with `perPage: 1`). Use a tag or commit the user names instead, if any.
3. Read the licence file and the README from that commit.
4. Propose a workflow name (a few words, which becomes the id `snake_case`) and one sentence with the task, the method and the data.
5. Ask the user once, in one message, to confirm: the repository and commit, the fork into their GitHub account, the workflow name, and a private publish on PERD. Mention the licence and any data terms you found. Wait for a clear yes. This one confirmation covers the fork, the push and the private publish of this repository. Anything else, such as forking a second repository or making a workflow public, needs its own yes.

## 3. Check PERD's current rules, then get the code

Call `read_doc` for `workflows/publishing` (and `search_docs` for `perd.toml`, pages or the operation decorators when the rework needs them). Where the guide and `references/rework-rules.md` differ, follow the guide, because it describes the platform as deployed.

Clone the original into a working folder, not into the user's folders:

```bash
mkdir -p work && git -C work init -q -b perd repo && \
git -C work/repo fetch -q --depth 1 https://github.com/OWNER/REPO.git COMMIT && \
git -C work/repo reset -q --hard COMMIT
```

Read the code, the README, the notebooks and the data files before running any of it, following `references/trust.md`. Stop and tell the user if the repository downloads and runs other code, reads credentials, contacts unexpected hosts or hides its purpose.

## 4. Reproduce a result

Set up the environment in `work/venv` as `references/checks.md` describes, install the original's requirements, and reproduce one number the original publishes, under its own procedure. Follow `references/evidence.md`. Keep every run below ten minutes: use fewer epochs or a data sample, and record that.

## 5. Write the rework

Follow `references/rework-rules.md`: `workflow.py`, a module with the method, `page.py`, `perd.toml` (start from the template), pinned `requirements.txt`, `README.md`, `CHANGELOG.md`, and `tests/` (write the two template tests unchanged, then add tests of the method and the operations). The templates are in `references/templates.md`. Keep the original's licence file and copyright line. Copy the original README to `docs/UPSTREAM_README.md` before writing the new one.

## 6. Test it as PERD builds it

Follow `references/checks.md`. Install the requirements and then PERD's worker SDK, and run the tests, which also render the page without a browser. If Docker is available, repeat this in PERD's `python:3.12-slim` image. Look at the results of the operations, not only at the exit code.

Collect the evidence in `references/evidence.md`: the reproduced number, the held-out number, the benchmark and the seed range. A model that loses to its benchmark can still be published, as long as the README and the page say so. If the original does not run, cannot be reproduced, or its licence or data terms forbid the use, stop here and give the user an honest refusal. Nothing is forked in that case.

## 7. Fork and push with the GitHub connector

Follow `references/github-connector.md`: `fork_repository`, wait for the fork, check that its default branch head is the pinned commit, `create_branch` named `perd`, then `push_files` with every new or changed text file in one commit. Record the commit SHA it returns.

## 8. Publish privately through the PERD MCP server

Call PERD `publish_workflow` with:

- `repository_url`: `https://github.com/LOGIN/REPO` (the fork)
- `ref`: the commit SHA from step 7, so the build uses exactly the tested files
- `name`, `summary`, and `version` `0.1.0` for a first publish
- `project_id` only if the user chose a project other than the personal one

It returns a `publish_id` at once, and the build runs on PERD's side. Call `get_publish_status` with that id about every 30 seconds, and tell the user the stage now and then rather than at every poll. A build takes about 3 minutes, and up to 15 minutes for a PyTorch image.

On `failed`, read `log_tail` and `error`, then follow the `manage-workflows` skill: fix the files, push a new commit to `perd`, and publish again with the new SHA. A failed build registers nothing, so the same version can be used again. A published version is immutable, so a changed publish of a published version needs the next version number.

The server publishes privately and has no way to make a workflow public. That choice stays with the user, in the PERD console.

## 9. Report

Reply with:

- the workflow id, version, operations, page and compute class, and that it is private
- the fork and the `perd` branch, as links
- the published, reproduced and held-out numbers and the benchmark, in one short table
- the deviations from the original and the reasons
- the points to check before a public listing (licence, data terms, weak results)

Close with one next step, such as running it once on PERD or making it public in the console after review.
