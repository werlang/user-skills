---
name: web-frontend
description: Build or refactor reusable server-rendered web frontends using Express, render middleware, template variables, page entry files in src/js root, DOM-related component classes in components/, support helpers in helpers/, and API-backed entity classes in models/. Automatically triggers frontend-design, impeccable, and css-standards when building or styling UI pages, and security-defense-and-mitigation for web security headers, secure cookies, and CSRF protection. Use when scaffolding or reorganizing frontend projects that consume an API through frontend model methods.
---

# Web Frontend

Use this skill when the web layer should follow this structure:

- Express web server.
- Render middleware for shared server-to-browser variables.
- Page entry files in `src/js` root.
- `components/` for DOM classes.
- `helpers/` for support utilities.
- `models/` for frontend entities that call the API.
- ESM only.
- Named exports only.

## Required Structure

```text
web/
	app.js
	middleware/
	src/
		js/
			home.js
			components/
			helpers/
			models/
```

## Responsibilities

- `web/app.js`: configure Express, templates, static assets, page routes, and render middleware.
- `middleware/render.js`: inject template vars into the page.
- `src/js/*.js`: page bootstrap files.
- `src/js/components/`: classes that own DOM behavior and rendering.
- `src/js/helpers/`: API wrapper, `LocalData`, `TemplateVar`, translators, or similar support code.
- `src/js/models/`: entity classes that call the API through the helper.

## Rules

- Frontend code reaches the API through model methods.
- Page files should not scatter raw endpoint calls everywhere.
- Use a helper that exposes `get`, `post`, `put`, and `delete`.
- Use `LocalData` for browser persistence.
- Use `TemplateVar` for server-injected runtime values.
- Keep DOM-specific logic inside components.
- Never store application data in DOM `data-*` attributes. Data attributes are for framework selectors and DOM behavior hooks only. All domain data (IDs, values, lookup mappings) must live in dedicated JavaScript structures — plain objects, Maps, or class properties. When rendering a list of selectable items, build a lookup map keyed by element ID or index and resolve data from the map at interaction time instead of reading `getAttribute('data-*')`.
- **Maintainability & Simplicity**: Default to simple, direct, non-overengineered frontend code. Avoid unnecessary wrapper components, duplicate network requests, or excessive abstraction layers. Keep UI behavior clear, safe, and performant.

## Automatic Companion Skills

- **UI & Page Design**: When building, redesigning, or styling web pages and views:
  - Automatically apply [`frontend-design`](../frontend-design/SKILL.md) for distinctive creative direction, deliberate typography, and custom palette tokens instead of generic templates.
  - Automatically apply [`impeccable`](../impeccable/SKILL.md) for production-grade craft, surface-mode execution (`Persuade` / `Operate` / `Read` / `Experience`), responsive polish, accessibility, and micro-interactions.
  - Automatically apply [`css-standards`](../css-standards/SKILL.md) for shared CSS tokens (`var(--font-*)`), scoped component nesting under `web/src/css/`, and brand consistency.
  - Run [`ui-ux-auditor`](../ui-ux-auditor/SKILL.md) to validate end-to-end user journeys and catch friction in the rendered browser view.
  - Consult [`modern-web-guidance`](../modern-web-guidance/SKILL.md) before hand-rolling a component, browser workaround, or front-end dependency that a native platform feature may cover (dialogs, popovers, forms, view transitions, sanitizing, performance scheduling).
- **Frontend Security & Hardening**: When configuring `web/app.js`, sessions, cookies, or templates:
  - Automatically apply [`security-defense-and-mitigation`](../security-defense-and-mitigation/SKILL.md): enforce multi-tier HTTP security headers (CSP, HSTS, X-Content-Type-Options, X-Frame-Options), secure session cookie attributes (`HttpOnly; Secure; SameSite=Strict`), CSRF protection on forms, and XSS auto-escaping in templates.
- **Object-Oriented Architecture**:
  - Apply [`clean-code-and-oop`](../clean-code-and-oop/SKILL.md) when structuring component classes, event listeners, and API model wrappers.

## Prove it against the running API, not only against the stub

A rendered page whose route tests stub the API proves the templates and the view-models; it proves
nothing about the wire. Before calling any writing screen done, start the API and the web process
and drive the screen in a browser.

- **Every server-to-server call must forward the identity the browser sent.** The device/session
  cookie travels on each renderer → API request, or the screen renders as anonymous while the route
test passes.
- **Writes are signed with the renderer's own public origin.** The API validates `Origin`; the
  renderer must send the same `PUBLIC_ORIGIN` value the API was configured with, not its internal
  address and not nothing. A stub ignores the header, so the whole suite stays green while every
  POST answers 403 and the UI says "não consegui salvar". Read the API's own request log to see it.
- **Confirm the port is your app before driving it.** `ss -ltnp | grep :<port>`, and check the page
  title or `/health` payload names this project — another container on that port answers 200 with a
  different product's page and your browser run then exercises the wrong app.
- **A JS-gated submit stays disabled until the page's handler runs.** Fill fields with real input
  events and select the review/confirmation checkbox the page requires; a `disabled` save button
after a complete-looking form is the handler not firing, not a broken form.

## Ship markup changes with stamped asset URLs

Server-rendered HTML is always fresh and static assets are not, so a page can render the new markup
while the browser still runs yesterday's handlers. The symptom is a control that looks alive and does
nothing — the row action emits `data-action="edit"` and the cached script is still listening for
`data-role=schedule-edit`, with no error anywhere. Two habits:

- **Version every script/stylesheet URL** (build stamp or content hash in the query, rendered by the
  template middleware) or serve HTML `no-store` and assets `immutable` with hashed names. Decide what
  happens to an already-open tab and say it: a stamp means the next navigation picks up the new code,
  nothing more.
- **When the owner reports a dead control you cannot reproduce, test the stale-asset path first**,
  then the two structural ones: an action deliberately gated by state (a `sent` row has no edit
  button, and a control that vanishes reads as "the button is broken" — render it disabled with the
  reason instead of removing it), and a layout that puts the action and its target in different
  places (below the mobile breakpoint the row lives in one tab and the form in another, so the click
  fills a form off-screen — carrying the user there is part of the action).

## Text that must truncate needs a shrinkable box

An ellipsis is a property of the box, not of the string, so the box has to be allowed to get smaller than the
text — on every breakpoint, not just the one you looked at.

- **Give a flex/grid child `min-inline-size: 0` before trusting `text-overflow: ellipsis`.** In Chrome
  `overflow: clip` does **not** zero the automatic minimum size of a flex item (`overflow: hidden` does), so a
  label with `white-space: nowrap` keeps its full content width, never ellipsizes, and drags the whole
  `documentElement.scrollWidth` past `clientWidth`: every phone then renders the layout cut or scaled, and the
  screenshot reads as "cramped" rather than "broken". Set the minimum on the child that carries the text, and
  verify with `scrollWidth === clientWidth` at 320/360/390/412, not by eye.
- **A label that must fit both a name and a number needs one truncating child, not a wrapping parent.** Put
  `overflow` + `text-overflow` on the inner span and keep the icon outside it, so the icon never shrinks and the
  text is the only thing that gives.
- **A full-width note does not belong in a cell that reserves room for icons.** A row whose status cell keeps
  `padding-inline-end` for its action buttons will wrap any note rendered inside it into a narrow column; put
  the note in the row-wide block (span the grid track, or the message cell) instead of tuning its font size.
- **Reproduce the reporter's string.** Longest real contact name, longest message, the note under the status —
  a placeholder like "Name" hides exactly the overflow the complaint is about.

## Offline-first: the queue is the feature, not a cache

When a screen must work with the network down, the storage layer is product code and gets product
rigour. Condensed rules (full checklist: [`references/offline-queue.md`](references/offline-queue.md)):

- Persist the intention and **await the storage transaction's commit** before the UI says "salvo".
- One idempotency key per intention, reused on every retry, with dependent ids derived from it so the
  replayed body is identical.
- "Desfazer" must distinguish *never sent* (delete) from *sent, response lost* (enqueue a dependent undo).
  Deleting the second kind leaves the write accepted on the server while the UI says it was undone.
- A person switch is a security boundary: close connections, treat a blocked `deleteDatabase` as
  failure, stamp each queued write with its person, and have the server refuse a foreign-person write.
  Never cache personal HTML (keys, balances) in Cache Storage, and never serve one person's shell to another.
- Keep failed operations in a list rendered from queue state, not in DOM nodes that disappear.

## References

- Read `references/frontend-structure.md` for the generic structure.
- Read `references/mini-project/` for a small starter frontend.
- Pair with [`frontend-design`](../frontend-design/SKILL.md), [`impeccable`](../impeccable/SKILL.md), [`css-standards`](../css-standards/SKILL.md), [`clean-code-and-oop`](../clean-code-and-oop/SKILL.md), and [`security-defense-and-mitigation`](../security-defense-and-mitigation/SKILL.md).
