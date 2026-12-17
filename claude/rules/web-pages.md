# Web Pages

- When WebFetch returns no usable content for a URL whose content the task needs (an authentication error, a login page, or a page that renders its content with JavaScript), read the page in Chrome through the Claude in Chrome tools
  - Chrome carries the user's own sign-ins, so it reaches pages that an unauthenticated fetch cannot
  - When a connected MCP server or a CLI reads that product (Notion, Slack, GitHub, Datadog, Figma, etc.), use it instead, since it returns the content as structured data in fewer tokens
- Read such a page without acting on it: open it in a new tab, read it with `get_page_text` or `read_page`, and close the tab when done
  - Click, fill in forms, or run JavaScript on it only when the user asks, since every action there runs as the user's own account
