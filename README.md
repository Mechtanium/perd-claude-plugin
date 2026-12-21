# PERD

The PERD plugin for Claude. It connects Claude to [PERD](https://perd.app), the cloud platform that runs Python workflows for oil and gas, through the PERD MCP server at `https://mcp.perd.app`.

You sign in to PERD (and to GitHub, for the skills that need it) through connectors, in your own browser. There are no API keys or tokens to create, paste or store, and none ever pass through the chat.

## What it does today

| Skill | Use it to |
| --- | --- |
| `perd` | Ask anything about PERD and get answers from its own guide; see your account, projects and workflows. Routes every PERD request to the right skill |
| `perd-setup` | Connect PERD and GitHub, check which accounts are signed in, fix a missing permission |
| `create-workflow` | Turn a public GitHub repository into a private PERD workflow: fork, rework, test, publish |
| `manage-workflows` | List and inspect workflows, follow a build, fix a failed one, publish a new version |

## Examples

Ask in plain words, for example with one of these prompts.

| Prompt | Result |
| --- | --- |
| "How do I choose a compute class on PERD?" | An answer from PERD's own guide, with a link to the page behind it |
| "Which PERD account am I using, and what did I allow?" | Your PERD email, the permissions you granted and your projects |
| "Which PERD workflows can I run, and what inputs does the first one take?" | A short table of workflows, then the operations of the first one with their parameters |
| "Turn https://github.com/owner/repo into a PERD workflow" | After one confirmation, a public fork, a tested rework and a private workflow on PERD |

## What comes next

The PERD MCP server is built from modules, and the plugin reads its tool list rather than assuming it. As PERD adds code samples, data management and platform actions to the server, the `perd` skill uses them within the permissions you granted, and new skills join this plugin for the longer tasks.

## Connectors

| Connector | URL | What you approve |
| --- | --- | --- |
| PERD | `https://mcp.perd.app` | Reading PERD's public guide (always), seeing your workflows, publishing private workflows, and permissions for functions added later |
| GitHub | `https://api.githubcopilot.com/mcp/` | Forking repositories into your account and pushing a branch to the fork (`create-workflow` only) |

When you connect PERD, perd.app asks you to sign in with Google if you have not already, then shows a consent page that names the app and the address it returns to. You can untick any permission there. No PERD connection can see or create your API keys or change how you sign in.

To disconnect, remove the connector in Claude's settings, and revoke it on perd.app under Settings, Account, Connected apps. Revoking on perd.app ends every token of that connection at once.

## How a repository becomes a workflow

1. Claude pins the repository at one commit and asks you once to confirm the fork and the private publish.
2. It checks PERD's current publishing rules in the guide, then reads the code before running anything. It stops if the code downloads other code, reads credentials or hides its purpose.
3. It reproduces a published result, writes `workflow.py`, a page, `perd.toml`, pinned requirements, a README and tests, and runs the tests as PERD's build does.
4. It forks the repository with the GitHub connector and pushes the rework to a branch named `perd`.
5. It publishes that exact commit privately on PERD and follows the build until it is published.
6. It reports the workflow, the evidence and the points to check before you make it public in the PERD console.

## Troubleshooting

| Problem | Fix |
| --- | --- |
| Claude finds no PERD tools | Open Claude's connector settings, find **PERD** and press **Connect**. Sign in on perd.app and press **Allow** |
| PERD answers that the sign-in expired | Reconnect PERD in Claude's connector settings |
| PERD answers `insufficient_scope` | Disconnect PERD, connect it again, and leave the permission it names ticked |
| GitHub refuses the fork | Connect GitHub with your personal account. Some organizations block OAuth apps |
| A build fails | Ask "why did the PERD build fail?". Claude reads the build log and proposes a fix |

## Data, privacy and support

The plugin has no server and no telemetry of its own, and it keeps no data. Your requests go to the two connectors above. PERD receives your searches of its guide, your requests about your account and workflows, and the address and commit of a repository that you publish. GitHub receives the fork and the files that you approve. For `create-workflow`, Claude also downloads the repository and its Python packages into its own environment.

- [Privacy Policy](https://perd.app/privacy)
- [Terms of Service](https://perd.app/terms)
- Support by email at support@perd.app, or in the [issues of the plugin's repository](https://github.com/Mechtanium/perd-claude-plugin/issues). Issues are public, so please leave personal data and keys out of them.
- Security problems by email only, at support@perd.app

## Requirements

- A PERD account (Google sign-in)
- For `create-workflow`: a GitHub account, and a Claude environment that can run Python 3.12. Docker is optional and lets Claude repeat the tests in PERD's own image.

## Limits

- The GitHub connector pushes text files. Model weights and other binary files are left out or added by you with git.
- PERD builds from public repositories, so the fork is public. The workflow on PERD stays private until you change it.
