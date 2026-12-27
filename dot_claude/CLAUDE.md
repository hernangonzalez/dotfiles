# Web browsing

For searching sites and reading web pages, use the first option that works:

1. **Obscura** (default): the `obscura` MCP tools, or
   `obscura fetch URL --dump markdown` in the shell.
2. **Obscura stealth**, only if 1 fails:
   `obscura fetch URL --stealth --platform macos --dump markdown`.
3. **Playwright** (the `playwright` MCP tools), only if 2 fails, or directly
   after 1 when the task needs clicks, forms or a login that stealth `fetch`
   can't do.

- A failure is an error, an empty page, a security check or captcha page, or a
  page without the content asked for. Exit code 0 is not proof: read the output.
- Try each step once per page, then move on. Once a site has failed a step,
  start at the step that worked for the rest of the session.
- If Playwright is blocked too, say so. Don't try to solve captchas.
- WebSearch is still fine for finding URLs.
- Check layout and visual work in Playwright: Obscura's rendering differs from
  real browsers.
