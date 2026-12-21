---
name: perd-setup
description: Connects the PERD MCP server (and GitHub, for skills that need it) to Claude and checks which accounts are signed in. Use when the user says "connect PERD", "sign in to PERD", "set up the PERD plugin", "which PERD account am I using", "is my GitHub connected", or when a PERD or GitHub tool is missing or answers that sign-in is needed or a scope is missing.
---

# Set up PERD

The plugin uses two connectors, each signed in with OAuth by the user in their own browser:

| Connector | Signs in with | Needed for |
| --- | --- | --- |
| PERD (`https://mcp.perd.app`) | The user's PERD account (Google sign-in on perd.app), then a consent page | Everything PERD: docs, account, workflows, and functions added later |
| GitHub (`https://api.githubcopilot.com/mcp/`) | The user's GitHub account | `create-workflow` only: forking a repository and pushing the rework |

No API key, personal access token or password passes through the chat or any file. Never ask for one, and if one is pasted, tell the user to revoke it, because a credential in a chat stays in its history.

## Steps

1. **Look for the tools.** PERD's include `whoami`, `search_docs` and `list_workflows`. GitHub's include `get_me`, `fork_repository` and `push_files`. Names may carry a prefix for their server.
2. **Missing PERD tools.** Tell the user to open Claude's connector settings, find **PERD** (added by this plugin), and press **Connect**. A perd.app page opens. They sign in with Google if they are not signed in already, read the consent page, which names the app and the address it returns to, and press **Allow**. Each permission on that page can be unticked; the docs need none. If their organization manages connectors, an administrator may have to add PERD first.
3. **Missing GitHub tools, when a skill needs them.** Tell the user to connect **GitHub** the same way and authorize their personal account. Forks land in the account that signs in.
4. **Check the accounts.** Call PERD `whoami` (and GitHub `get_me` if it is needed). Report the PERD email, the scopes granted, and the projects the connection can work in, in two or three lines.
5. **Scopes.** A task needs the scope its tools name: `workflows:read` to see workflows, `workflows:publish` to publish. If `whoami` lacks one, tell the user to disconnect PERD, connect again, and leave that permission ticked. New PERD functions may bring new scopes, which an existing connection only gets by reconnecting.

## Errors

- `401` or `invalid_token`: the sign-in expired or was revoked. Reconnect PERD in Claude's connector settings.
- `403` with `insufficient_scope`: reconnect and allow the scope it names.
- GitHub `Resource not accessible` on a fork usually means the sign-in covers an organization that blocks OAuth apps. Fork into the personal account instead.

## Disconnecting

The user can disconnect in Claude's connector settings. To cut access on PERD's side as well, they open **Settings → Account → Connected apps** on perd.app and revoke Claude there. Revoking ends every token of that connection at once.
