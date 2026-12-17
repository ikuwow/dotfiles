# Web Pages

- When a connected MCP server or a CLI reads a product (Notion, Slack, GitHub, Datadog, Figma, etc.), read that product's URLs through it before WebFetch or Chrome, since it reads the product through its API without driving the user's browser
- When WebFetch or the `web-fetch` subagent returns no usable content for a URL (an authentication error, a login page, or a notice to enable JavaScript), read the page in Chrome through the Claude in Chrome tools, with `get_page_text` or `read_page`
  - Chrome carries the user's own sign-ins and runs the page's JavaScript
  - Click, fill in forms, or run JavaScript on the page only when the user asks, since every action there runs as the user's own account
