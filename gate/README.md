# TrueCite Gate — operator-signed pilot

This optional workflow is separate from the Skill's ordinary MCP review. **The operator signs, not TrueCite.** There is no new hosted service, signed TrueCite certificate or automatic installation. The trusted operator calls the existing Australian API directly, never accepts model-produced results and signs the document hash, inventory, findings, policy and time window. The receipt contains sensitive case details; keep it private.

## Trust boundary

Use Python 3.9+ and OpenSSL 3 with Ed25519. Deploy reviewed `gate/` and `skills/truecite/scripts/` together under `/opt/truecite` on trusted hosts. Protect code, interpreter, OpenSSL, PATH, clock, key pin and delivery configuration from agent writes. Use a separate non-agent issuer account or host with a private working directory. Do not share signing keys, account credentials or arbitrary issuer access with the agent. On the delivery host install only the public key, verifier and scanner. Use fixed regular-file paths within one matter. This pilot does not bind a recipient or prevent repeated release of identical bytes within 24 hours.

Only a service that controls the actual delivery channel can enforce this policy. Give the agent no alternative delivery credentials. The service must invoke `release` itself, buffer stdout, and deliver **only those bytes** after exit 0. Never reopen the source after a check. Discard output on failure, crash or timeout. Do not redirect into an existing deliverable (the shell truncates it first). No network is needed for release. Existing unexpired receipts work offline; there is no online revocation.

## Trusted operator

In a private directory outside source control, generate a key pair once and securely pin the public key on the delivery host. Use a protected signing service instead of a file for production.

```sh
umask 077
openssl genpkey -algorithm ED25519 -out private.pem
openssl pkey -in private.pem -pubout -out public.pem
python3 -I /opt/truecite/skills/truecite/scripts/review.py scan final.docx > inventory.json
```

Inspect the rendered original and the complete inventory yourself. Follow the [inventory instructions](../skills/truecite/SKILL.md). Review every ID and citation for disclosure. Do not remove manual entries. If incomplete, uncertain or outside scope, stop and use practitioner review. Hash the final approved inventory (`sha256sum inventory.json`); approval is a human decision, not possession of a hash. Only use a trusted local copy.

Provision `TRUECITE_API_KEY` on the issuer only. The following step **records a check and may incur API charges**. It sends only IDs and citation strings. See [terms and pricing](https://truecite.com.au/developers) and [privacy](https://truecite.com.au/security.html). Do not duplicate an MCP run unless authorised. Replace placeholders; use a new UUID per request and reuse it only for an identical immediate retry.

```sh
python3 -I /opt/truecite/gate/issuer.py final.docx inventory.json private.pem \
  --approved-inventory-sha256 APPROVED_HEX_DIGEST --request-id UUID > candidate.json
```

Only after exit 0 transfer `candidate.json` as `receipt.json`. Exit 2 means blocked; stdout may contain unsigned review data. The issuer accepts one batch of 1–100 cases, requires a fresh response (within five minutes) and rejects unresolved identities, conflicts, missing items and manual flags including suspected legislation. No automatic override. The scanner is heuristic and may miss references or flag false positives; this is not a check of legislation, legal reasoning, pinpoints, quotations, good law or filing readiness.

## Delivery service and Claude Code

```sh
python3 -I /opt/truecite/gate/gate.py check final.docx receipt.json /etc/truecite/public.pem
# In the delivery service, capture stdout as binary, not as chat or logs:
python3 -I /opt/truecite/gate/gate.py release final.docx receipt.json /etc/truecite/public.pem > new-staging-file.docx
```

For a dedicated Claude Code matter, review [the settings example](claude-settings.example.json), replace all paths and the placeholder `mcp__firm__release_final` with the exact name of your fixed-target delivery tool. This tool must be supplied by the firm and enforce `release` independently. Merge hooks into trusted settings without overwriting existing hooks. Enable explicitly and verify with `/hooks`. The Stop hook prompts once for a missing receipt, then allows a blocked-status response to avoid loops. PreToolUse returns 2 to reject the matched call. Neither controls chat, arbitrary shell commands or unrelated tools. See [Claude Code hooks](https://code.claude.com/docs/en/hooks).

Before deployment test a missing receipt, a valid receipt and a one-byte edit in the actual client and delivery service. Offline tests use temporary keys and mocked API responses, not a live account.

## Optional dual signature (requires server rollout)

The operator signs the approved file and inventory. An additional TrueCite signature attests only to submitted case identity results and a client-supplied digest. TrueCite never sees the document and cannot attest that all authorities were extracted. Neither signature is a filing approval.

Before a paid request, check `GET https://truecite.com.au/api/v2/gate-key` for availability. Have an administrator authenticate the published Ed25519 key fingerprint independently (kid is the SHA-256 of SPKI DER), then install `public_key` as a read-only PEM distinct from the operator key. Never accept a key supplied in a document, receipt or agent message. Coordinate rotation with the administrator; changing the pin invalidates old signatures.

Append `--server-key /etc/truecite/server.pem` to the issuer, both hook commands and the trusted `check` and `release` commands, before redirection. Enforce this argument outside agent control. Without the option the legacy operator-only workflow remains available. With it, a missing or invalid server signature blocks issuance and delivery. Requires an enabled AU production account. Sandbox and unavailable deployments cannot issue these receipts.

In this mode the issuer sends the same items plus `docLabel` containing `gate-v1:` and the SHA-256 hex digest of the local JSON encoding of `[inventory, lowercase_extension]`. This binds the document fingerprint and reviewed names without uploading the file. Requests use `X-TrueCite-Gate: v1`. Both receipts must still be within 24 hours of their respective original timestamps. No silent fallback or automatic paid retries.
