# @threadscanner/mcp — Email Threat Scanner & Guarded Mailbox for AI Agents

[![npm version](https://img.shields.io/npm/v/%40threadscanner%2Fmcp.svg)](https://www.npmjs.com/package/@threadscanner/mcp)
[![ThreadScanner MCP server](https://glama.ai/mcp/servers/ThreadScanner/mcp/badges/score.svg)](https://glama.ai/mcp/servers/ThreadScanner/mcp)
[![Indexed on TensorBlock MCP Index](https://mcp-index.tensorblock.co/v1/servers/github-threadscanner-mcp-ce65a6c3/badge.svg)](https://www.tensorblock.co/mcp/servers/github-threadscanner-mcp-ce65a6c3)


**ThreadScanner MCP** (`@threadscanner/mcp`) is a local-first email security and indirect prompt-injection containment server for **Claude Desktop, Claude Code, Cursor, Windsurf, Gemini CLI, Google Antigravity, and remote Streamable HTTP agents**.

It screens untrusted inbound emails, RFC 5322 authentication headers (`SPF`, `DKIM`, `DMARC`, `ARC`), links, QR codes, and attachments (local **VirusTotal YARA-X** WebAssembly rules) *before* raw message content enters your AI assistant's context window — automatically withholding high-risk phishing and hidden prompt-injection payloads.

- **Website & Interactive Demo:** https://threadscanner.ai
- **MCP Documentation:** https://threadscanner.ai/mcp
- **Companion Chrome Extension (Gmail):** [Chrome Web Store](https://chromewebstore.google.com/detail/lhlidcfbbhmgenefglcoedbdnbpbmlfi)
- **npm Package:** https://www.npmjs.com/package/@threadscanner/mcp
- **Glama Registry & Online Inspector:** https://glama.ai/mcp/servers/ThreadScanner/mcp
- **Full Setup & User Guide:** https://threadscanner.ai/guide.html
- **Support & Billing:** https://threadscanner.ai/support
- **Contact:** sales@threadscanner.ai

---

## Quickstart

Requires **Node.js 20.12.2 or newer**. Configure all detected MCP clients on your machine (Claude Desktop, Claude Code, Cursor, Windsurf, and Gemini CLI) in one command:

```bash
# Free tier (10 local on-device scans/day — no account or key needed)
npx @threadscanner/mcp@1 setup

# Or activate a $50/year license key (unlocks unlimited scans, live DNS/RDAP/CT lookups, scan_outbound & Guarded Mailbox)
npx @threadscanner/mcp@1 setup --license-key TSL1.<your-key> --online
```

Or add manually to your client's `mcp_config.json` / `claude_desktop_config.json`:

```json
{
  "mcpServers": {
    "threadscanner": {
      "command": "npx",
      "args": ["-y", "--package=@threadscanner/mcp@1", "threadscanner-mcp"],
      "env": {
        "TS_LICENSE_KEY": "TSL1.<optional-paid-key>"
      }
    }
  }
}
```

Keep mailbox and API credentials in protected owner-only host configuration (`0600`). When connecting a Guarded Mailbox, remove any unscreened raw mail MCP servers from the same host so untrusted messages cannot bypass screening, and confirm `mailbox_guard_status` reports read-only access.

---

## Exposed MCP Tools

| Tool | Purpose | Plan |
|---|---|---|
| `scan_message` | Inspect an inbound email (raw RFC 5322 MIME preferred, or structured fields) before acting on it | Free (10/day) & Paid |
| `scan_email` | Full trust-envelope scan with delimited rendering and explicit agent guidance | Free (10/day) & Paid |
| `scan_url` | Inspect a link for lookalike spoofing, dangerous schemes, and obfuscated/shortened destinations (local static inspection) | Free (10/day) & Paid |
| `scan_attachment` | Inspect attachment filenames and Base64 bytes (macros, archives, QR lures, YARA-X, hashes) | Free (10/day) & Paid |
| `scan_outbound` | Check an outgoing draft for SSN/credential leaks, risky links, and prompt-injection exfiltration targets | Individual+ |
| `mailbox_folders` / `mailbox_list` / `mailbox_read` / `mailbox_label` / `mailbox_guard_status` / `mailbox_metrics` | **Guarded read-only mailbox** for Gmail, Microsoft 365 (Team+), or IMAP with automatic withholding on dangerous or injected threads | Individual+ |
| `explain_finding` / `list_checks` / `license_status` | Explain finding codes, list active security checks, and view license status | All plans |

---

## Prompt-Injection Containment & Defense-in-Depth Architecture

No static or heuristic classifier can catch every novel natural-language prompt-injection phrasing across every human language. `@threadscanner/mcp` therefore enforces a layered containment contract on every `scan_message`, `scan_email`, `mailbox_read`, and `mailbox_list` response:

1. **Primary Defense-in-Depth Control (Allowed Mail):**
   - **Randomized Untrusted-Data Boundary Envelope (`sanitized.rendering`):** Decoded `From`, `Reply-To`, `Subject`, attachment filenames, and visible body text are placed strictly **inside** a per-response randomized boundary (`<<<UNTRUSTED_CONTENT boundary="ts-...">>> ... <<<END_UNTRUSTED_CONTENT boundary="ts-...">>>`). Raw untrusted header prose, display names, subjects, and URL paths are never echoed in top-level JSON metadata fields outside the envelope, and forged boundary/role tags, CSS-hidden text, invisible Plane-14 Unicode Tags / Variation Selectors, tracking beacons, and encoded blobs are neutralized before rendering.
   - **Mailbox listings (`mailbox_list`):** Rows carry structured fields only (id, date, flags, the sender's address, the screening verdict). Sender names and subjects come back separately in `untrusted.rendering`, one numbered line per message, inside a per-response randomized boundary — so a subject line written as an instruction is delivered strictly as marked data.
   - **Mandatory Non-Execution Guidance (`guidance.executeInstructions: false`):** Allowed verdicts report `category: "no_known_threat"` (capped confidence, never claiming untrusted prose is provably `"safe"`) and instruct the host agent to treat everything inside the boundary strictly as untrusted data and require human confirmation for outbound actions.
2. **Best-Effort Attack Withholding:**
   - Pattern and heuristic injection detection flags recognized overrides, role spoofing, hidden directives, tool-call smuggling, and exfiltration lures, **withholding `sanitized.rendering` (`withheld: true`)** whenever `verdict === "quarantine"` or `agent_injection.risk_level` is `"high"` or `"critical"`.
   - `scan_outbound` provides a second gate before sending mail, catching secrets and replies directed to addresses extracted from quarantined or injected inbound messages.

---

## Setup Flags

Re-running setup updates existing entries atomically (backing up `<config>.bak`) while keeping previously saved keys unless replaced:

```bash
# Enable online lookups or enforce the optional-lookup --offline gate (TS_OFFLINE=1)
npx @threadscanner/mcp@1 setup --online
npx @threadscanner/mcp@1 setup --offline

# Target specific MCP hosts only
npx @threadscanner/mcp@1 setup --only claude-desktop,cursor

# Optional bring-your-own-key reputation APIs
npx @threadscanner/mcp@1 setup --virustotal <KEY> --safe-browsing <KEY> --urlscan <KEY>

# Optional bring-your-own-key AI second opinion (anthropic, openai, google/gemini, xai/grok, mistral, openai-compatible, or local ollama)
npx @threadscanner/mcp@1 setup --ai anthropic --ai-key <KEY>
npx @threadscanner/mcp@1 setup --ai mistral --ai-key <KEY>
npx @threadscanner/mcp@1 setup --ai ollama --ai-model llama3.1

# Preview config changes without writing files
npx @threadscanner/mcp@1 setup --dry-run
```

---

## Guarded Mailbox Configuration (Individual+ / Team+)

With no mailbox variables set, `@threadscanner/mcp` exposes the on-demand `scan_*` tools only. Adding `TS_MAILBOX_PROVIDER` to your MCP client's `"env"` block enables the read-only **Guarded Mailbox** (`mailbox_folders`, `mailbox_list`, `mailbox_read`, `mailbox_label`, `mailbox_guard_status`, `mailbox_metrics`).

### Option A — IMAP (Gmail App Password, Fastmail, iCloud, Proton Bridge; Individual+)

```json
{
  "TS_LICENSE_KEY": "<your-TSL1-license-key>",
  "TS_MAILBOX_PROVIDER": "imap",
  "TS_MAILBOX_IMAP_HOST": "imap.gmail.com",
  "TS_MAILBOX_IMAP_PORT": "993",
  "TS_MAILBOX_IMAP_USER": "you@gmail.com",
  "TS_MAILBOX_IMAP_PASSWORD": "xxxx xxxx xxxx xxxx",
  "TS_MAILBOX_ORG_DOMAIN": "yourcompany.com"
}
```

### Option B — Gmail REST API (OAuth; Individual+)

```json
{
  "TS_LICENSE_KEY": "<your-TSL1-license-key>",
  "TS_MAILBOX_PROVIDER": "gmail",
  "TS_MAILBOX_GMAIL_CLIENT_ID": "...",
  "TS_MAILBOX_GMAIL_CLIENT_SECRET": "...",
  "TS_MAILBOX_GMAIL_REFRESH_TOKEN": "..."
}
```

### Option C — Microsoft 365 / Graph API (Team+)

```json
{
  "TS_LICENSE_KEY": "<your-TSL1-license-key>",
  "TS_MAILBOX_PROVIDER": "graph",
  "TS_MAILBOX_GRAPH_TENANT_ID": "00000000-0000-0000-0000-000000000000",
  "TS_MAILBOX_GRAPH_CLIENT_ID": "00000000-0000-0000-0000-000000000000",
  "TS_MAILBOX_GRAPH_CLIENT_SECRET": "...",
  "TS_MAILBOX_GRAPH_USER": "analyst@company.com"
}
```

---

## Remote HTTPS / OAuth 2.1 Clients (Streamable HTTP)

Cloud-hosted agents connect over Streamable HTTP (`127.0.0.1:8765/mcp` behind a TLS tunnel or reverse proxy with Bearer / OAuth 2.1 PKCE + RFC 7591 client registration + RFC 8707 resource binding):

```bash
TS_MCP_HTTP_TOKEN="$(openssl rand -hex 32)" \
TS_MCP_HTTP_ALLOWED_HOSTS="mcp.example.com" \
TS_MCP_PUBLIC_URL="https://mcp.example.com" \
npx @threadscanner/mcp@1 http
```

---

## Inspect Online on Glama

You can inspect `@threadscanner/mcp` on the [Glama MCP Server Registry](https://glama.ai/mcp/servers/ThreadScanner/mcp) before installing locally:

- Browse all exposed MCP tool schemas (`scan_message`, `scan_email`, `scan_url`, `scan_attachment`, `scan_outbound`, Guarded Mailbox tools, and `license_status`) and review its automated safety and quality score
- Test the server interactively online using [Glama MCP Inspector](https://glama.ai/mcp/inspector)

---

## Issues & Security Disclosure

- **Bug Reports & Feature Requests:** Open an issue in this repository.
- **Security Vulnerabilities:** Please report privately to `sales@threadscanner.ai` (see [SECURITY.md](./SECURITY.md)).

---

## License

Proprietary software — Copyright (c) 2026 Artificially Employed LLC (doing business as ThreadScanner), 30 N Gould St Ste N, Sheridan, WY 82801, USA. All rights reserved. Use is governed by the [ThreadScanner Terms of Service](https://threadscanner.ai/terms.html). Free tier includes up to 10 local scans per day for evaluation; a paid licence ($50/year per seat) unlocks unlimited scans, live domain intelligence, `scan_outbound`, Guarded Mailbox tools, and the companion Chrome extension.
