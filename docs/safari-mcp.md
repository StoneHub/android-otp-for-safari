# Safari and Apple FM: existing MCP paths (historical note)

Research checkpoint: October 17, 2026. Kept for reference; this repository is deprecated in favor of [TailOps](https://github.com/StoneHub/tailops-monitor) and its Android companion work. For active Safari extension work, see [Safari Agent](https://github.com/StoneHub/safari-agent).

## Safari as an agent tool

Apple already ships Safari MCP in Safari 27 and Technology Preview 247. [WebKit's announcement](https://webkit.org/blog/18136/introducing-the-safari-mcp-server-for-web-developers/) documents page text/HTML extraction, JavaScript evaluation, DOM interactions, tabs, console messages, and network inspection. Screenshots are an available tool, not required for every interaction.

The installed `safaridriver --help` includes `--mcp`, a stdio JSON-RPC server mode. The documented setup requires web developer features and remote automation/external agents. Those settings were not enabled during this research.

WebKit says the server cannot access personal Safari information such as AutoFill or other browser activity. Apple's [WebDriver documentation](https://developer.apple.com/documentation/safari-developer-tools/webdriver) describes automation isolated from normal browsing data. Attachment to an ordinary existing signed-in tab remains untested here; do not assume it replaces access to the user's Messages session.

## Apple FM calling MCP tools

This is the other direction: a local model choosing tools exposed by MCP. The [official MCP Swift SDK](https://github.com/modelcontextprotocol/swift-sdk) provides clients and servers. Apple's [Foundation Models framework](https://developer.apple.com/foundation-models-framework/) provides native model access and tool calling. An app can adapt an MCP tool to an FM tool, with permissions and execution checks owned by the app.

Existing third-party work includes [apfel](https://github.com/Arthur-Ficial/apfel), whose repository documents attaching MCP tool servers to Apple's on-device model. This establishes that the pattern exists; it is not an audit or installation recommendation.

We can prototype a small read-only FM-to-Safari adapter. First verify the built-in server's session boundary, then expose only the needed tools. That is a proposal, not implemented Safari OTP functionality.

## Keep the OTP workflow small

The OTP extension already calls Apple FM through its bundled native extension. It requires no MCP. A general agent server introduces unrelated setup and permissions; any such product should be a separate scoped experiment.

No unannounced Apple roadmap is assumed here.
