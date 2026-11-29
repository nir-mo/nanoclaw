---
name: group-admin
description: Change how the bot engages in a chat, from the conversation itself — make it reply to every message (always-reply) or only on mention (lurk), inspect or flip chat wirings. Use when the operator asks things like "reply to everything here", "stop replying to everything", "תענה על הכל", "תפסיק לענות על הכל", or wants to manage another group's engagement from this chat.
---

# Group engagement admin (chat-side)

You can change chat engagement yourself with the in-container `ncl` CLI.
Sensitive updates raise an **approval card** to the operator — tell them to
expect one and to approve it.

Modes:
- **always-reply** — `engage_mode "pattern"` with pattern `"."` (respond to every message)
- **lurk** — `engage_mode "mention"` (respond only when addressed; unaddressed
  messages are still stored silently as context)

## From the main agent (full CLI scope)

```
ncl wirings list                      # find the wiring: match the group name / platform id
ncl wirings update <wiring-id> --engage-mode pattern --engage-pattern .
ncl wirings update <wiring-id> --engage-mode mention
```

## From a regular group agent (default scope)

You may only touch **this chat's own wiring**, and only its engage fields:

```
ncl wirings get <wiring-id>
ncl wirings update <wiring-id> --engage-mode pattern --engage-pattern .
```

If you don't know the wiring id and `ncl wirings list` is denied by scope,
ask the operator to do it from the main agent instead.

## Notes

- Changes apply **immediately** — the router re-reads the wiring on every message.
- A nightly host policy auto-**upgrades** groups whose WhatsApp name contains
  "bot"/"בוט" to always-reply. It never downgrades, so changes made here stick.
  To keep a group lurking long-term, keep בוט out of its name.
- Never change anything beyond engage_mode / engage_pattern unless the
  operator explicitly asks.
