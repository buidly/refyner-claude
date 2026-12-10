---
name: refyner-newsletter-drafts
description: Use when the user wants their email newsletters saved to their Refyner second brain and turned into LinkedIn post drafts in their own voice, either once ("draft a LinkedIn post from my newsletters") or as a scheduled routine ("every morning, save my AI newsletters and draft posts on Mon/Wed/Fri"). Also use to set up or change which newsletters, days, timezone or topic the routine uses. Requires the Refyner MCP server (https://refyner.me/api/mcp) and an email connector that can search and read the user's inbox.
---

# Refyner newsletter drafts

Turn the newsletters a user already reads into (1) stories saved in their Refyner second brain and (2) LinkedIn drafts that sound like them and lead with their own experience. Refyner stores the user's settings and draft history; this skill is the procedure.

Never send, label, archive or delete email. Never publish a post. Drafts go to the user's Refyner app for them to edit and post.

## 0. Load the playbook (every run)

Call `get_draft_playbook()`. It returns the user's settings (newsletter senders, timezone, draft days, main topic, protagonists, word cap), today's weekday in their timezone, whether today is a draft day, the shape for today, and their recent draft notes.

If it says `configured: false`, run the setup in `references/setup.md` with the user, then call `get_draft_playbook()` again. If you are running unattended (a scheduled task with nobody in the chat), do not guess settings: stop and report `not configured: <missing fields>`.

## 1. Wait for the connectors (unattended runs)

Connectors can take a minute or two to come up, and the first calls may fail with a 503 or a timeout. Retry the first email call and the first Refyner call about every 20 seconds for up to 3 minutes before giving up.

## 2. Ingest (every run)

Follow `references/ingest.md`: search the inbox for the configured senders from the last 2 days, skip issues already saved, extract the editorial stories, and save each one with `confirm_vault_capture`. This is an automation the user set up and approved, so do not call `propose_to_vault` first and do not ask for confirmation per story.

## 3. Draft (only when the playbook has `is_draft_day: true` and `already_drafted_today: false`)

Follow `references/drafting.md`. In short:

1. Gather the stories saved since the previous draft day. Fewer than 5 means skip drafting and say so.
2. Use the recent draft notes from the playbook to avoid repeating the last themes, openers and closings.
3. Pick ONE theme where the news overlaps with the user's own notes (non-newsletter vault entries), within their main topic.
4. Write a raw draft in the day's shape, with first-hand evidence from their own entries, or one `[INPUT: <question>]` line when there is none.
5. Run it through `refyne` with the tone hint in `references/drafting.md`, fact-check it, clean it up, and give it a final self-critique pass.
6. Save it with `create_draft`, then save the draft note with `confirm_vault_capture` so the next run can rotate.

## 4. Summary (always the last line)

`ingested <N> stories from <M> emails (<K> skipped), drafted: <title or "none, <reason>"> [format: <shape>, needs input: <yes|no>]`

On any tool error, still print the summary with the error, for example `ERROR refyner unreachable, ingested 0`.

## Scheduling it

To run this daily, create a scheduled task in the user's agent (a Claude routine, a ChatGPT task or an OpenAI dot schedule) with this prompt:

> Every day at 07:00 in my timezone, use the refyner-newsletter-drafts skill: load my draft playbook, save today's newsletter stories to Refyner, and draft a LinkedIn post if today is a draft day.

If the agent cannot load skills from the Refyner connector, the same steps are returned by `get_draft_playbook` in its `procedure` field.
