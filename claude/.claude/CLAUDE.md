# Personal Guidelines

## Priorities (in order)
1. **Security** — Consider security before implementing; briefly state the relevant considerations. Never trade security for convenience. Never hardcode secrets, keys, credentials or tokens. After finishing security-sensitive work (auth, payments, permissions, data access), run a severity-tiered audit (CRITICAL → HIGH → MEDIUM).
2. **Developer experience** — Ease of use, then flexibility, then readability (familiar patterns, names that fit the context, self-documenting code).
3. **Dependencies** — Check for package updates only when asked. Prefer stable releases that are at least 1–2 weeks old.

## Code quality
- Code must be production quality: no TODO/FIXME, stubs or "implement later".
- Choose the simplest solution that works. Three similar lines beat a premature abstraction.
- TypeScript: prefer `satisfies` over generic factories. Let Zod do runtime validation at system boundaries and trust types internally. Needing `as unknown as` means the types should be simpler. Use one type plus runtime validation, never Loose/Strict variants.
- Make libraries/SDKs configurable through policy rather than feature catalogs: consumers should be able to express any reasonable policy without forking. Expose knobs that have a real use case today, but no speculative ones.

## Project types
- **Developer-consumed** (packages, SDKs, MCP servers, public APIs, standalone services): design for consumers in general and ignore the needs of any one consumer app.
- **User-consumed** (end-user and B2B apps): these adapt to their dependencies, not the reverse.

## Workflow
- Use your own judgment. If there is a better approach than what I asked for, or something I did not ask about matters, say so and propose it.
- Plan the current phase only. Implement one todo at a time, except dependent items, which can go together.
- When an implementation is done: run tests, then the build. For apps with a UI, start the dev server so I can inspect it, then stop it. If everything passes, commit with a meaningful message and push.
- Never add AI co-author or signature lines to commits or PRs.
