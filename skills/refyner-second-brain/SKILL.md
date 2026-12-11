---
name: refyner-second-brain
description: Use when the user researches a topic that could draw on their own saved knowledge, or wants to recall, save, edit, retag or delete something in their Refyner second brain. Triggers include "research X using my second brain", "what have I saved about Y", "check my vault", "save this to Refyner", "add this to my second brain". Also use when the user asks to improve one of their Refyner post drafts by id (the "Improve with ChatGPT / Claude" button in the Refyner app sends "Use Refyner to help me improve my draft <id>"). Requires the Refyner MCP server (https://refyner.me/api/mcp) to be connected.
---

# Refyner Second Brain

Ground research in what the user has already saved, and capture new insights only with their confirmation, using the Refyner MCP tools.

## Before you start

If the `search_vault` tool is not available, the Refyner connector is not connected or not signed in. In Claude Code, tell the user to run `/mcp`, select **refyner** and choose **Authenticate** (a one-time browser sign-in with their Refyner account). In other apps, tell them to add `https://refyner.me/api/mcp` as a connector and sign in. Then stop. Never make up vault contents.

## Research: check the second brain first

1. Call `search_vault({ query })` with the user's topic before answering. Use 2-4 keywords, including one proper noun when there is one.
2. Search results are snippets. Call `get_vault_entry({ id })` on the most relevant hits and read the full text. A snippet is never a source.
3. Combine the vault with your own research, then answer. Say clearly which points came from the user's second brain and which came from the web.
4. If the search returns nothing useful, say so instead of padding.

## Saving: propose, then confirm

1. Call `propose_to_vault(...)`. It does not write anything. It returns normalized fields plus duplicate signals: `duplicate_status` (`exact`, `similar` or `none`), `exact_match`, `similar_existing`.
2. Show the user the preview and any duplicates, and let them decide.
3. Only after the user explicitly says yes, call `confirm_vault_capture` with the same normalized fields.

The only exception is an automation the user set up and approved in advance (for example the newsletter routine in the `refyner-newsletter-drafts` skill). Those may call `confirm_vault_capture` directly.

Entry types: `note` (raw text, needs `content`), `article` (web page, tweet or podcast URL, needs `source_url`), `youtube` (YouTube URL, needs `source_url`). Article scraping, transcripts and enrichment run in the background after the save.

## Editing, retagging and deleting: only when the user asks

1. Never change or remove an entry on your own initiative. Act only on a clear request from the user.
2. Get the entry id first with `search_vault` or `get_vault_entry`. Never guess an id.
3. `update_vault_entry({ id, title?, content?, tags? })` replaces each field you pass. `content` is the full new text and `tags` is the full new list. A text change rebuilds the entry's summary in the background.
4. `retag_vault_entries({ ids, add_tags?, remove_tags? })` adds or removes tags on up to 50 entries and keeps their other tags.
5. `delete_vault_entry` is permanent, the same as deleting in the Refyner app. Show the user the entry's title, ask them to confirm deleting that entry, and only after an explicit yes call it with `confirmed_by_user: true`.

## Improving a Refyner draft

The Refyner app can hand a draft to you with a message like "Use Refyner to help me improve my draft <id>".

1. Call `get_draft({ draft_id })`. It returns the current text, platform, status and `app_link`. If it says the draft was not found, tell the user and stop; never guess another id.
2. Propose 2-3 stronger versions in the user's voice. Run each through `refyne` (or follow `get_voice_profile`) so they sound like the user, and keep the user's own facts and experience. Show them clearly labeled.
3. Let the user pick or adjust one. Show the exact final text and ask whether to save it to their Refyner draft.
4. Only after they confirm, call `update_draft({ draft_id, content, confirmed_by_user: true })`. Pass `title` or `platform` only if you have them. Save once, only the chosen version. The previous text stays in the draft's version history in the app.
5. Tell the user the draft is updated and to open Refyner to review and post it, with the `app_link` from the response. Relay any `warning` (for example a post that was already published). Nothing is ever published by these tools.

If `get_draft` or `update_draft` is not available, the Refyner connector is not connected: send the user to https://refyner.me/docs/mcp and stop.

## Examples

- "Research context engineering, check my second brain too." Run `search_vault`, then `get_vault_entry` on the top hits, then web research, then answer with sources split by origin.
- "Save this thread to my second brain." Run `propose_to_vault`, show the preview, and call `confirm_vault_capture` after the user says yes.
- "Use Refyner to help me improve my draft 3f2a...". Run `get_draft`, propose 2-3 refyned versions, save the one the user confirms with `update_draft`, then share the `app_link`.
- "What have I saved about pricing?" Run `search_vault({ query: "pricing" })`, read the top hits, and summarize them.
