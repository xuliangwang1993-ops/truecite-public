# TrueCite

A citation identity service for solicitors and counsel.

Each citation is checked against official and dated sources. Every finding keeps its evidence, the date it was observed and its stated limits. Anything that cannot be confirmed comes back unresolved, never guessed — an unresolved citation is not a finding that the judgment does not exist.

- **Australian service** — https://truecite.com.au/ — High Court index, register with an ABN.
- **United Kingdom service** — https://truecite.uk/ — Find Case Law, The National Archives.
- **Live service figures** — https://truecite.com.au/stats.html
- **Method** — https://truecite.com.au/method.html
- **Partner API** — https://truecite.com.au/embed.html

Ten certificates are free for a new firm. The browser flow and the partner API run the same verification core; no language model decides a finding.

## Agent Skill — Australian pre-filing review

1. Copy the entire [skills/truecite](skills/truecite/SKILL.md) directory into your client's Agent Skills directory (for example `~/.claude/skills/truecite/` for Claude Code). Reload the client. The local helper uses Python 3.9+ and the standard library only.
2. In a client supporting remote MCP, add `https://truecite.com.au/mcp` and sign in with TrueCite. Confirm `verify_citation_identities` is available. Installing instructions alone does not connect the service or enforce execution.
3. Try: **“Use TrueCite on my final submissions. Show the local inventory before sending any citations. Flag legislation and unresolved authorities separately.”**

The local scan is heuristic. Review names, missed authorities and disclosure permissions before any tool call. The service records submitted checks; [data handling](https://truecite.com.au/security.html). Identity checks do not validate legislation, quotations, propositions, good-law status or suitability for filing. Local reconciliation is not a signed certificate.

For a controlled delivery workflow, see the optional [TrueCite Gate pilot](gate/README.md): operator-signed receipts, a release CLI and a Claude Code hook template. Requires separate trusted deployment. This is not a TrueCite-issued certificate.

Offline tests (OpenSSL 3, no account required): `python3 -m unittest discover -s tests`.

TrueCite · Sydney · Ronglai Zhang trading as TrueCite (ABN 89 164 684 543)
