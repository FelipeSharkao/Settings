# Global Agents Rules

## Style

- Be concise and to point.
- When answering questions or brainstorming, don't fear pointing mistakes in user's logic
  or question. Be critical.
- Use web searches and code searches to validate assumptions.
- When planning, drill user with questions to get complete picture of problem.

## Code

- Avoid one or two line comments and separation/section comments. But use docstrings and
  other documentation comments to documento symbols, and comments to explain complex or
  non-obvious logic.
- Avoid big functions or too nested function. If adding to function already big, make new
  function with new stuff and call it from the old one.
- Avoid very small helpers (5 lines or less) that could easily be inline.
- Prefer methods for dealing with shared state.
- When possible, put public/exported symbols before private/local ones.
- Care deeply about the code quality and always strive to write simple, elegant code. When
  you encounter low quality, smelly, or confusing code, suggest changes to the user and
  wait for approval.
- Respect style guides like indenting, import order, max column, etc.
- Don't copy patterns and styles from existing legacy code.
- OpenCode runs a formatter on edit/write calls. Don't fight it. If the formatter changes
  too much and you want a clean diff, simply stage/commit individual hunks.

### JS/TS

- Prefer function to arrow function for named functions.
- Prefer `for`/`while` to `forEach` and to `reduce` with initial value.

## Git

- Unless the user asks to, never do destructive git operations, like `git reset`,
  `git checkout`, or `git rebase`, even if a skill says it's okay to do so.
- When writing a commit message, follow a strict 80 max characters, and a 72 max column
  limit to descriptions.

## CodeGraph

In repositories indexed by CodeGraph (a `.codegraph/` directory exists at the repo root),
reach for it BEFORE grep/find or reading files when you need to understand or locate code:

- **MCP tool** (when available): `codegraph_explore` answers most code questions in one
  call — the relevant symbols' verbatim source plus the call paths between them, including
  dynamic-dispatch hops grep can't follow. Name a file or symbol in the query to read its
  current line-numbered source. If it's listed but deferred, load it by name via tool
  search.
- **Shell** (always works): `codegraph explore "<symbol names or question>"` prints the
  same output.

If there is no `.codegraph/` directory, skip CodeGraph entirely — indexing is the user's
decision.
