---
name: refyner-second-brain
description: Use when the user researches a topic that could draw on their own saved knowledge, or wants to recall or save something in their Refyner second brain. Triggers include "research X using my second brain", "what have I saved about Y", "check my vault", "save this to Refyner", "add this to my second brain". Requires the Refyner MCP server (https://refyner.me/api/mcp) to be connected.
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

## Examples

- "Research context engineering, check my second brain too." Run `search_vault`, then `get_vault_entry` on the top hits, then web research, then answer with sources split by origin.
- "Save this thread to my second brain." Run `propose_to_vault`, show the preview, and call `confirm_vault_capture` after the user says yes.
- "What have I saved about pricing?" Run `search_vault({ query: "pricing" })`, read the top hits, and summarize them.
