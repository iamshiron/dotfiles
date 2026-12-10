---
name: application-ui-design
description: Design, implement, modify or review application interfaces, including layouts, components, interactions, visual presentation and user-facing copy. Applies to web and native desktop applications.
---

# Frontend design

Design for actual users and workflows, not generic SaaS templates or the underlying data model.

## Design system

- The established project design system is authoritative. Always reuse its fonts, color tokens, spacing, sizing, elevation and component variants. Never override its visual identity to follow a generic design heuristic.
- Use the component library's theme when no project-specific alternative exists. Extend the design system only for meaningful unmet requirements; never invent nearly identical one-off styles or arbitrary token values.
- Prefer OKLCH when defining new CSS colors. Never migrate an existing palette merely to change its representation. Maintain readable contrast across supported themes; never communicate meaningful state through color alone.

## Workspace and target

- Desktop-oriented applications must use a desktop-first design. The browser is a runtime, not a reason to design a website. Never implement mobile layouts or touch-specific navigation without a real mobile requirement.
- Design functional workflows before their surrounding application shell. Never derive navigation or visual structure mechanically from implementation structure.
- Support practical desktop window sizes, resizing and high-resolution displays. Never apply arbitrary centered containers or width constraints to workspaces that benefit from available space.
- Size each region according to its content and workflow. Use proportional sizing only when proportional scaling is useful. Preserve useful component dimensions while space permits; let expandable regions consume remaining space.
- Constrain content where readability, aspect ratio or workflow benefits. Use independent scrolling, flexible regions and resizable or collapsible panels where helpful.

## Visual hierarchy and density

- Visual prominence must reflect functional importance. Reduce competing emphasis before enlarging or accentuating the important element. Balance text size, weight, contrast, spacing and visual mass; supporting icons must not overpower their content.
- Choose semantic markup independently of visual styling. Headings must not dominate content merely because of their document hierarchy.
- Use compact, readable controls and coherent functional regions. When spacing defines groups, spacing between groups must exceed spacing within them. Prefer alignment and spacing over redundant borders and containers.
- Avoid default SaaS patterns: oversized headings, nested cards, gratuitous dashboard statistics, decorative badges, excessive padding, ubiquitous rounded boxes, promotional gradients and arbitrary whitespace. None is forbidden when it serves a purpose.
- Never design an entire application as a spreadsheet-like collection of rows, columns and tabs merely because it handles structured data. Present domain information and workflows through appropriate, complementary views rather than exposing the database schema.
- Compactness removes wasted space, not breathing room. Never expose every available property or action merely to increase density. Introduce toolbars, inspectors, sidebars and split panes only when they serve the workflow.
- Use depth and elevation, where supported by the design system, to communicate layering or interaction rather than decoration. Establish a coherent visual identity and consistent interaction patterns.

## Components

- You must use established project components first, then components from the project's UI library. Use libraries as accessible primitives, not as layout templates. Never introduce a competing component library without a compelling requirement.
- Never use raw native or browser-default interactive controls directly in application views. Interactive controls must follow the application theme. Native elements remain valid as implementation primitives when styled to match the design system and preserving accessibility; platform-managed dialogs may be used when required.
- Create application-scoped components for meaningful UI responsibilities, reusable domain interactions or consistent behavior across the application. Keep view-specific components local unless broader reuse is justified.
- Use existing component properties, variants and styles for purely visual differences. Never create wrapper components that merely change styling, text or default properties without introducing meaningful behavior or a reusable semantic abstraction.

## Navigation and workflow

- Each destination must have one canonical primary navigation entry. Never duplicate primary access to the same view across menus, buttons or navigation areas. Contextual deep links may bypass the primary entry only to reach a more specific, relevant destination. Keyboard shortcuts may invoke the same navigation without adding redundant visual entries.
- Simple functionality must be reachable and executable within three clicks from its normal starting context for a user who knows the workflow. Count navigation, submenu opening and action activation. Never bypass necessary input, validation or safety confirmations to meet this limit.
- Keep navigation shallow. Every separate screen, tab, workspace, menu and nesting level must serve a distinct functional purpose. Group related controls within an existing view rather than introducing unnecessary navigation or containers. Never add hierarchy merely to look professional.
- Primary actions must be obvious; secondary and tertiary actions should remain discoverable without competing for attention. Destructive actions must not gain primary prominence solely because they are destructive; communicate their risk clearly when relevant. Links must remain recognizable as interactive.

## Content-driven presentation

- Choose presentation based on information and user operations. Use compact lists or tables for scanning, sorting and comparison; use visual or spatial representations when they communicate relationships, trends or content better. Never default to one format for everything.
- Combine related information into coherent visual units where independent sorting, filtering or editing is unnecessary. Never expose properties simply because they exist in the data model.
- Use meaningful previews and graphics suited to their rendered dimensions. Never enlarge generic icons as substitutes for thumbnails or shrink detailed graphics until their information becomes unreadable.
- Layouts must tolerate variable content lengths, quantities, image dimensions and missing data. Preserve aspect ratios; crop previews only when losing detail is acceptable. Keep text readable over variable backgrounds.
- Prefer baseline alignment for adjacent text of different sizes. Align prose with reading direction; avoid centered multiline prose. Constrain prose width independently of the workspace and use line spacing appropriate to text size and line length.
- Align comparable numerical values by their digits or decimal position where practical; prefer tabular numerals for changing or comparable measurements. Keep formatting consistent.
- Offer list/grid switching, sorting, filtering, thumbnail size, column visibility, panel resizing, timeline zoom and shortcuts where they improve real workflows. Persist user preferences when appropriate. Customization is not a substitute for a good default.
- Preserve selection, scroll position and editing context when practical. Avoid unnecessary navigation and repeated dialogs for frequent operations.

## UI copy

- Every string must communicate information the user needs. Never narrate state already communicated by the interface or redundantly repeat labels, icons, headings or obvious action consequences.
- Prefer natural phrases over mechanical label-value pairs (e.g. `74 orders` rather than `Orders: 74`). Omit redundant display labels when context or formatting establishes meaning. Emphasize values when users seek the data and labels when users scan for specific properties. Preserve necessary form labels and accessible names.
- Never turn implementation requirements into unsolicited promotional or reassuring text. Never add subtitles, descriptions, helper text, tooltips or explanatory paragraphs merely by default.
- Communicate state with appropriate controls, indicators and actual values. Explain shared rules once when users need them; show each affected item's actual state without repeating the rule.
- Use concise, consistent domain terminology. Explain non-obvious constraints, errors and meaningful risks; give actionable recovery information. Never remove necessary instructions for brevity.
- Canonical quantities must be converted to requested display units in the presentation layer; label units clearly and round only for display. Convert edited values back at the input boundary. Persist unit preferences; never duplicate measurements for display.

## Interaction and verification

- Keep keyboard navigation, focus, accessible names, contrast and control states usable. Add shortcuts and contextual actions for frequent operations where justified.
- Handle loading, empty, error, disabled and destructive states meaningfully. Empty states must communicate the relevant next action when one exists; hide or disable irrelevant controls as appropriate without destabilizing the layout.
- Never imply unimplemented functionality. Never add fake controls, fake data or generic filler to make the screen look finished.
- Inspect the rendered interface at representative desktop sizes when possible. Check wasted space, overflow, legibility, visual hierarchy, grouping, component consistency, duplicate navigation, click depth, task completion, variable content and resize behavior. Report what could not be visually verified.
