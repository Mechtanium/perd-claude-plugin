---
name: manage-workflows
description: Manages the user's PERD workflows through the PERD MCP server. Lists them, shows one with its operations, follows a publish, explains and fixes a failed build, and publishes a new version. Use when the user asks "list my PERD workflows", "what does this workflow take", "is my workflow published yet", "why did the PERD build fail", "check my publish" or "publish a new version", or when create-workflow gets a failed publish.
---

# Manage workflows

Uses the PERD MCP server's `list_workflows`, `get_workflow` and `get_publish_status` (scope `workflows:read`), and `publish_workflow` (scope `workflows:publish`). If they are missing, follow `perd-setup` first. The `perd` skill's rules apply.

## Follow a publish

Call `get_publish_status` with the `publish_id`. The answer holds `state` (`building`, `published` or `failed`), `stage`, `percent`, `log_tail` (the last lines of the build log), and either `result` or `error`.

- `building`: poll again in about 30 seconds. Report the stage when it changes, not at every poll.
- `published`: report the workflow id, version, operations, page and compute class from `result`, and any `warnings`.
- `failed`: diagnose from `error` and `log_tail` with the table below.

If the `publish_id` is lost, call `get_workflow` with the workflow id: a version that appears there was published.

## Common failures

For a failure the table does not cover, `search_docs` with words from the error, and read the matching page of the guide.

| Sign in the log | Cause | Fix |
| --- | --- | --- |
| `ResolutionImpossible`, `conflicting dependencies` | A pin in `requirements.txt` clashes with `perd-worker`'s protobuf or grpcio pins | Loosen or remove that pin, test again |
| `No matching distribution found for torch==...+cpu` | The CPU index line is missing | Add the CPU index line from the guide's page `workflows/build` above `torch==2.10.0` |
| `ModuleNotFoundError` in the describe step | A dependency is missing, or `workflow.py` imports a heavy package at the top | Add it to `requirements.txt`, or move the import inside the function |
| Describe step times out or runs out of memory | Importing `workflow.py` trains, downloads or reads data | Move that work into the operations |
| `check_page` or `page` errors | The page fails its dry render | Repeat the tests in create-workflow's `references/checks.md` and fix the page |
| `E: Unable to locate package` | `setup.sh` names a wrong apt package | Fix the package name for Debian bookworm |
| `perd.toml` errors | A key outside the schema, or a summary over 500 characters | Compare with the template in create-workflow's `references/templates.md` |
| `clone` fails | The fork is private, or the ref does not exist | Check the fork is public and publish with the pushed commit SHA |
| `ALREADY_EXISTS` | The version is already published | Publish with the next version, such as `0.1.1` |
| `PERMISSION_DENIED` on the workflow id | Another account owns that id | Choose another name, or pass a distinct `workflow_id` |

After a fix, push a new commit to the fork's `perd` branch with the GitHub connector and call `publish_workflow` again with the new SHA. A failed build registers nothing, so the same version can be used again.

## A new version

For changes to a published workflow, push the change to `perd`, add an entry to `CHANGELOG.md`, and publish with the next version number. Versions are immutable once published.

## List and inspect workflows

Call `list_workflows` with `mine_only: true` for the user's own, or without it for everything they can run. Give the id, name, latest version and visibility, as a short table. For one workflow, `get_workflow` returns its versions and the operations with their parameters, which is what a user needs to call it from the `perd` Python library (the guide's library pages show the call).

## Visibility

The server publishes privately and cannot change visibility. To share a workflow, the user opens it in the PERD console and chooses project, organization or public.
