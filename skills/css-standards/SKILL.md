---
name: css-standards
description: Enforce reusable, brand-aware CSS architecture for public web apps by owning shared tokens in a common stylesheet, importing page entrypoints first, keeping component partials scoped, using native CSS nesting consistently, and following media-query and color-token conventions. Automatically pairs with frontend-design for typographic pairing and palette direction, and impeccable for responsive craft and accessibility.
---

# CSS Standards

Use this skill when a frontend project needs a consistent, maintainable CSS architecture for shared tokens, page entry styles, component partials, and brand-driven visual language.

## Automatic Companion Skills

- **Aesthetic Direction & Tokens**: Pair with [`frontend-design`](../frontend-design/SKILL.md) to define intentional palettes, display/body typographic hierarchies, and avoid generic templated defaults.
- **Craft & Accessibility**: Pair with [`impeccable`](../impeccable/SKILL.md) for surface modes, responsive spacing floors, dark/light theme tokens, and accessible focus states.
- **Validation**: Pair with [`ui-ux-auditor`](../ui-ux-auditor/SKILL.md) to visually audit rendered styles and breakpoint transitions in real browser views.
- **Platform Reference**: Consult [`modern-web-guidance`](../modern-web-guidance/SKILL.md) (a pinned local copy of the browser vendors' guides) before hand-rolling a component, effect or workaround the platform may already provide.

## Scope

- Applies to styles under `web/src/css/`.
- Applies to class names used in `web/view/*.html`.
- Applies to browser components that toggle visual state from `web/src/js/components/`.

## Visual Direction

- Prefer a warm, readable public app appearance over a generic admin-style theme.
- Keep hero sections, event/showcase layouts, and modal/profile surfaces visually consistent.
- Preserve existing brand cues and palette tokens rather than introducing a new theme.
- Avoid migrating the site toward a different source project's palette or generic admin UI language.

## Typography and Icons

- Define default fonts, font family CSS variables (`var(--font-body)`, `var(--font-display)`, `var(--font-mono)`) and any other relevant font variables to the project and icon imports in the shared tokens/common stylesheet.
- Always use font CSS variables (`var(--font-*)`) instead of hardcoding literal font family names in leaf or partial stylesheets.
- Do not add new font or icon imports inside leaf CSS files.
- Reserve special accent typefaces for the cases the UI already uses, not for arbitrary styling.
- Prefer a single shared icon system for the app. Keep icon styling tied to the package-provided CSS variables or documented API instead of version-pinned font-family names.
- Keep visible labels alongside icons in buttons, chips, cards, links, and modal actions unless the control is already clearly labeled for accessibility.

## Responsive Rules

- CSS must be mobile first: define the base layout for `0px` first, then enhance it with `min-width` media queries.
- Do not use `max-width` breakpoints unless the user explicitly asks for them.
- Use this default breakpoint scale:
  - `Base`: `0`
  - `sm`: `640px`
  - `md`: `768px`
  - `lg`: `1024px`
  - `xl`: `1280px`
  - `2xl`: `1536px`
- Keep responsive overrides close to the selectors they modify rather than moving them to a detached responsive section.
- When a repository already has its own documented breakpoint contract, follow that local rule instead of introducing a competing scale.
- On phone layouts, prefer flush section shells when they improve readability: outer wrappers may drop to `padding: 0`, large sections/panels/modals may tighten to a smaller radius, and the breathing room should move into inner headers, bodies, facts, and action rows instead of staying on the outer shell.
- Restore the roomier framed-card treatment at the first upward breakpoint used by the project rather than preserving desktop gutters on narrow screens.
- Use media queries for page-level layout (entry files, page shells, global navigation). Use `@container` queries for reusable components that can sit in containers of different widths (cards, panels, list items), with `container-type: inline-size` on the component root or its host. A component partial should not read the viewport width.
- Use `dvh`/`svh`/`lvh` for full-height shells instead of `vh`, so mobile browser bars appearing or disappearing do not break the layout.
- Scale type with `clamp()` that mixes a `rem` and a viewport (or container) unit, never a bare `vw`/`cqi` font size.

## Modern Platform Defaults

These apply unless the project's own documented browser-support policy says otherwise. The policy belongs to the project (`AGENTS.md`/`CLAUDE.md`). Without one, treat Baseline Widely available features as safe and feature-detect anything newer (`@supports`) with a working fallback.

- **Cascade layers**: In a new stylesheet tree, declare the layer order once, before any import, in the page entry (for example `@layer tokens, components;` then `@import "./tokens.css" layer(tokens);`). Leave page-entry rules unlayered so they win. In an existing project without layers, do not layer only some files: unlayered rules always beat layered ones, so a partial retrofit silently changes priority.
- **Low-priority defaults**: Wrap one-off, easily overridable defaults and incidental filters in `:where()` so they add zero specificity, instead of raising specificity elsewhere. Combined with layers, this is how cascade conflicts get solved without `!important`.
- **Logical properties**: Prefer `margin-inline`, `padding-block`, `inset-inline-start`, `inline-size` and similar where the value should flip in right-to-left text. Keep physical properties where it should not (for example a shadow offset or a deliberately left-anchored decoration).
- **Color scheme**: Always declare `color-scheme` on `:root` in `tokens.css`. A single-theme app declares only its scheme (`color-scheme: light`), which adds no dark theme and keeps native scrollbars and form controls consistent. A dual-theme app declares `light dark` and defines its theme tokens with `light-dark()`.
- **Motion**: Put `scroll-behavior: smooth` and non-essential transitions or animations inside `@media (prefers-reduced-motion: no-preference)`. Prefer individual transform properties (`translate`, `scale`, `rotate`) over composing `transform` strings for hover lifts and state changes.
- **Text**: Use `text-wrap: balance` on headings and `text-wrap: pretty` on short body copy. Use `overflow-wrap`, not the legacy `word-wrap` alias.
- **Clipping**: Prefer `overflow: clip` to `overflow: hidden` when content should only be clipped, because `hidden` creates a scroll container.
- **State selectors**: Use `:has()`, `:focus-visible`, `:user-invalid`/`:user-valid` and `[open]` to style from native state instead of toggling mirror classes from JavaScript.
- **Native primitives first**: Style `<dialog>`, the Popover API, `<details>` and native form controls (`accent-color`, `::backdrop`, `@starting-style` for entry animation) before building custom overlay or toggle CSS. For deep, current guidance on any of these, read [`modern-web-guidance`](../modern-web-guidance/SKILL.md).

## Containing Single-Line Text (Grid And Flex)

A `nowrap` + `text-overflow: ellipsis` line truncates only when the box itself is narrower than its text — the clipping applies to the element, so if the element grew, nothing looks clipped.

- A `display: grid` wrapper with no `grid-template-columns` gets one implicit `auto` column sized to **max-content**, so the child renders at its full text width inside a capped parent track (measured: a 416px track holding a 1263px child), overlaps the next track, and never shows an ellipsis — even with `overflow: clip` plus `text-overflow: ellipsis` on the child. Declare `grid-template-columns: minmax(0, 1fr)` on that wrapper.
- Same failure in flex: an item's automatic minimum size is its content unless it gets `min-inline-size: 0`.
- A child wider than its parent is the signature of this bug. Measure `child.getBoundingClientRect().width` against `parent.getBoundingClientRect().width`, and read `getComputedStyle(wrapper).gridTemplateColumns` for the resolved tracks. Never diagnose it by reading the CSS alone: every declaration that *looks* correct is present and still does nothing.

## Rows That Stretch (Grid Inside A Grown Container)

The same wrapper can be wrong in the other axis. `align-content: normal` on a grid behaves as `stretch`: when the container is taller than its content — a grid form body inside a `flex: 1` pane, a `dvh` shell, a card with a fixed minimum height — the excess is divided among the auto-sized rows and every item grows with its row.

- Turning a `flex` row into a `grid` row under such a parent inflates its children. Measured on one form: the same control is 44px at a 900px-tall window and 124px at 1400px, because the row absorbed the slack, not the button. Flex lines do not stretch this way, so a row that looked right as `flex` is not automatically right as `grid`.
- A `min-block-size` in `rem` is no protection: the track stretches the item regardless of what the item declares.
- Fix the distribution, not just the one control: declare `align-content: start` on the grid that grows, so rows keep their content height and the slack stays at the end. Pin the item too (`align-items: start` on the grid, or `align-self: start`) when the row may legitimately be taller.
- This is a pre-existing latent bug, not one the grid change creates: controls that already sat in those stretched rows were inflated before, and the new grid only makes it visible on the element someone complained about.
- Verify by sweeping viewport **heights**, not just widths: measure the same elements at a short window and a tall one (for example 1280×900, 1512×1100, 1280×1400). A layout claim that holds at the height you happened to open is not a verified layout.

## Selector Nesting

- Prefer native CSS nesting for a component's pseudo-elements, states, descendants, and component-local parts. Keep the component root as the outer rule so related selectors stay colocated.
- Use `&` when the nested selector changes the same element: `&:hover`, `&:focus-visible`, `&::before`, `&::backdrop`, `&[open]`, and `&.is-active`.
- Use a bare nested selector for a descendant: `.modal-dialog {}` inside `.modal {}` means `.modal .modal-dialog`.
- Nest state rules inside the element they modify. Write `.modal-close { &:hover { ... } }`, not a separate `.modal-close:hover` block at the component root.
- Keep nesting shallow. A component root, its local part, and that part's state is a useful default; avoid deep selector chains and nesting unrelated component roots.
- Keep global rules, shared structural classes, and independently reusable component roots flat. Use nesting for ownership and colocation, not as a replacement for clear class names.

Preferred shape:

```css
.modal {
    /* Root styles */

    &::backdrop {
        /* Pseudo-element of .modal */
    }

    &:not([open]) {
        /* State of .modal */
    }

    .modal-dialog {
        /* Descendant owned by .modal */
    }

    .modal-close {
        /* Descendant owned by .modal */

        &:hover {
            /* State of .modal-close */
        }
    }
}
```

## Core Rules

1. `web/src/css/tokens.css` owns shared CSS variables, font imports, and global browser chrome such as scrollbar styling.
2. Page CSS entry files should import `./tokens.css` first, then the component partials they need.
3. Reuse existing shared color tokens and font variables (`var(--font-*)`) from the shared stylesheet instead of hardcoding duplicate palette values or literal font strings.
4. Use `var(--token)` for pure shared colors and font family variables (`var(--font-body)`, `var(--font-display)`, etc.).
5. Use `rgb(from var(--token) r g b / alpha)` when a shared color needs opacity.
6. Use `color-mix(...)` or another standards-compliant blend only when the result is not a pure shared color.
7. Prefer consistent plain-CSS media queries using `min-width` and the shared breakpoint scale: `640px`, `768px`, `1024px`, `1280px`, `1536px`.
8. Keep page entry files as composition layers: imports first, then only page-level layout and one-off scaffolding.
9. Shared structural shells should live in reusable classes such as `.surface-host` and `.surface-card`, or equivalent project naming, rather than being re-declared inside every semantic component selector.
10. Each reusable UI component should own its style file. If a page entry starts carrying multiple component roots, extract them instead of extending the entry file.
11. If a page-specific component is only a contextual variant of a reusable component, keep the shared visual primitive in the reusable component file and limit the page-specific file to contextual overrides and container-specific states.
12. If multiple page-scoped components share the same visual primitive and there is no reusable base component yet, extract a small shared partial or shared structural class instead of duplicating rules or pushing them back into the entry file.
13. Prefer multiple classes on the same element when structure and meaning are different concerns: semantic classes for purpose and JS hooks, structural classes for reusable shells and spacing contracts. Do not use `data-*` attributes. Never store domain data (IDs, values, lookup mappings) in data attributes — that data belongs in JavaScript structures resolved at interaction time.
14. Prefer native CSS nesting within each component file: nest pseudo-elements, same-element states with `&`, and component-owned descendants under their root selector. Follow the `&` versus descendant rules in the Selector Nesting section.
15. Keep responsive overrides in the same component file as the base styles they modify.
16. Keep component styles in their existing partials such as `modal.css`, `menu.css`, `toast.css`, etc., rather than creating new ones for one-off treatments. If a new reusable visual primitive emerges, give it its own CSS partial instead of burying it in an unrelated page file.
17. Prefer CSS class toggles over inline styles. Dynamic asset URLs or one-off image backgrounds are the exception, not the default.
18. Keep interactions visually controlled: subtle lift, border shifts, and shadow changes are usually better than aggressive transforms or high-contrast effects.
19. Scope `&[hidden] { display: none; }` inside component selectors (or use higher-hierarchy `[hidden]` selectors) whenever a component rule sets an explicit `display` property, ensuring `[hidden]` takes effect without needing `!important`.

## Structural Classes

- Separate semantic classes from structural classes whenever a project has repeated shells.
- Semantic classes should answer what the element is in the product: `.panel`, `.profile-card`, `.settings-section`, `.feature-grid`.
- Structural classes should answer what reusable shell pattern it uses: `.surface-host`, `.surface-card`, `.surface-subtle`, or whatever equivalent naming the project already uses.
- Prefer adding a structural class in markup over inventing a new selector that only restates border, radius, background, shadow, and base padding.
- Keep the structural class layer small. This is not a license to turn the project into utility-class soup.
- When HTML is generated from JavaScript, include the structural class in the generated `className` so client-rendered elements follow the same visual contract as server-rendered markup.

## Guardrails

- Do not import a new design system or generic admin theme.
- **Absolute prohibition: never use `!important` under any circumstances.** It is a dirty quickfix that breaks the cascade and is forbidden in all new and modified CSS. Resolve cascade conflicts with component ownership, selector specificity, source order, or a structural class. If a conflict cannot be resolved without `!important`, refactor the conflicting rules instead.
- When using the HTML `hidden` attribute on an element whose component CSS sets explicit `display` values (e.g. `display: flex`, `display: grid`, `display: block`), nest `&[hidden] { display: none; }` inside the component root selector or use higher-hierarchy selectors. Generic base `[hidden] { display: none; }` rules have single attribute specificity `(0, 1, 0)` and lower cascade priority than component selectors setting `display`, so they will be overridden unless component specificity is specified.
- Do not migrate the visual language toward a source project's unrelated palette.
- Do not add dark-mode-only treatments unless explicitly requested.
- Do not mix `max-width` and `min-width` strategies in the same stylesheet by default.
- Do not introduce alternate icon systems or ad hoc glyph conventions when the project already has a shared icon setup.
- Do not hardcode palette colors, fonts, radii, or shadows in component files when an existing shared token already covers the need.
- Keep hover, focus, and error states readable against the existing brand colors.
- Do not force desktop-style floating card shells on phones when a flatter flush section or sheet reads better.

## Review Checklist

- Does the page entry file stay slim and act as composition instead of owning leaf component blocks?
- Does the change reuse `tokens.css` tokens and shared globals?
- Do pure colors use `var(--token)`, alpha variants `rgb(from var(--token) r g b / alpha)`, and non-pure blends `color-mix(...)`?
- Does the style live in the correct page or component CSS file?
- Are nested selectors used for component internals and states where that matches the project’s CSS style?
- Are responsive rules mobile first and limited to `min-width` queries with the shared breakpoint scale?
- Do reusable components respond to their container (`@container`) rather than the viewport, and do full-height shells use `dvh`/`svh` instead of `vh`?
- Is `color-scheme` declared on `:root`, and are smooth scrolling and non-essential motion gated behind `prefers-reduced-motion: no-preference`?
- If the stylesheet tree uses `@layer`, is the order declared once up front and applied to every partial (no partial retrofit)?
- Are logical properties used where the value should flip in right-to-left layouts?
- Do responsive overrides stay colocated with the component they modify?
- On phones, do outer shells use the available width efficiently, with breathing room pushed inward instead of trapped in desktop wrapper padding?
- Do icon treatments follow the shared icon setup instead of introducing a second icon system or version-pinned font-family names?
- Are new visual states driven by classes rather than DOM style mutation?
- Does the change introduce zero `!important` declarations (it must — `!important` is absolutely prohibited)?
- Does every nowrap/ellipsis line sit in a track or row that can actually shrink (`minmax(0, 1fr)` + `min-inline-size: 0`), so the clip engages instead of the box growing past its parent?
- Do controls keep their designed heights at a tall viewport (1400px) as well as a short one (900px) — no grid row absorbing the slack of a `flex: 1` parent and stretching its items?
- Does the result still feel like the existing site rather than a new theme?

## References

- Read `references/css-standards.md` for the generic rules.
- Read `references/mini-project/` for a small starter CSS structure.
