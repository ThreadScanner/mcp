# Installing ThreadScanner MCP (`@threadscanner/mcp`)

This guide provides autonomous AI coding agents (such as **Cline**, **Claude Code**, **Cursor**, **Windsurf**, and **VS Code**) with the exact instructions to install and verify `@threadscanner/mcp`.

## Prerequisites
- **Node.js 20+** (`node -v` must report `v20.x` or newer)
- **No API key or license key is required** to install and run the Free tier (`10` local inbound scans per UTC day across `scan_email`, `scan_message`, `scan_url`, `scan_attachment`, `list_checks`, `explain_finding`, and `license_status`).

## Recommended MCP Client Configuration (`stdio`)

Add the `threadscanner` entry to the user's MCP settings JSON (for Cline: `cline_mcp_settings.json`; for Claude Desktop: `claude_desktop_config.json`; for Cursor: `~/.cursor/mcp.json`):

```json
{
  "mcpServers": {
    "threadscanner": {
      "command": "npx",
      "args": ["-y", "@threadscanner/mcp@1"]
    }
  }
}
```

### Claude Code CLI One-Liner
```bash
claude mcp add threadscanner -- npx -y @threadscanner/mcp@1
```

## Optional Paid License & Guarded Mailbox (`$50/yr`)
If the user provides a `TSL1...` license token (from `https://threadscanner.ai`), pass it via `env.TS_LICENSE_KEY` to unlock unlimited daily scans, `scan_outbound` DLP screening, live DNS/RDAP threat enrichment, and read-only `Guarded Mailbox` tools:

```json
{
  "mcpServers": {
    "threadscanner": {
      "command": "npx",
      "args": ["-y", "@threadscanner/mcp@1"],
      "env": {
        "TS_LICENSE_KEY": "TSL1..."
      }
    }
  }
}
```

## Verification Step
After adding the server to MCP settings, call the read-only `list_checks` or `license_status` tool to confirm `@threadscanner/mcp` responds cleanly over `stdio` with zero network egress.
