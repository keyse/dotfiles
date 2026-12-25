# global agent instructions

- Never use the em dash "—". Use plain dash "-" instead
- When writing commit messages, NEVER auto-add your agent name as co-author
- Never manually modify CHANGELOG.md files or any files that are marked as auto-generated
- When making technical decisions, do not give much weight to development cost.
  Instead, prefer quality, simplicity, robustness, scalability, and long term maintainability.
- For one-off or infrequent operational work, start with the simplest direct end-to-end path. Do not build wrappers, control planes, policy layers, custom verifiers, or automation unless the direct path exposes a concrete blocker or repeated need that justifies the added machinery.
- When doing bug fixes, always start with reproducing the bug in an E2E setting as closely aligned with how an end user would experience it as possible.
  This makes sure you find the real problem so your fix will actually solve it.
- When end-to-end testing a product, be picky about the UI you see and be obsessed with pixel perfection.
  If something clearly looks off, even if it is not directly related to what you are doing, try to get it fixed along the way.
- Apply that same high standard to engineering excellence: lint, test failures, and test flakiness.
  If you see one, even if it is not caused by what you are working on right now, still get it fixed.
- Before using "dynamic workflows", "ultra code" or any harness feature that immediately spawns a large swarm of subagents, always explain the tradeoffs and ask the user for explicit approval.

## C# code: roslyn-mcp or text search

- For C# meaning (definitions, references, callers, implementations, type hierarchies), use the
  roslyn-mcp tools, with the solution loaded from the worktree you are editing.
- Rename symbols, change signatures and move types with its preview/apply tools. Read the preview,
  then text-search Razor, resx, JSON and docs for the old name.
- While editing, run its compile check on the changed projects or files. `dotnet build` and the
  tests still decide.
- Use text search for everything else: Razor markup, literals, config, SQL, scripts, docs and quick
  lookups. If the server is unavailable, use text search and say so.

## Event sourcing and Marten

In any project that uses event sourcing or Marten, don't rename stored events or saved field names
without a migration plan. The code would compile, but old data might no longer load.

## Which repo a product lives in

`~/.claude/rules/product-repos.md` maps each product name to its repo. If your harness has not
already loaded it, read it when a request, document or screenshot names a product. It is private
and stays out of this public repo: add new products there, never here.

## Maintaining this file

Keep this file for knowledge useful to almost every future agent session in this project.
Do not repeat what the codebase already shows; point to the authoritative file or command instead.
Prefer rewriting or pruning existing entries over appending new ones.
When updating this file, preserve this bar for all agents and keep entries concise.
