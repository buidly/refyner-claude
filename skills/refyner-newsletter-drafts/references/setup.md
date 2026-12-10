# Setup: configure the draft playbook

Run this once, in a conversation with the user, when `get_draft_playbook()` returns `configured: false` or when the user asks to change their newsletters, days, timezone or topic.

Ask only for the missing fields the playbook lists. Keep it to one short message per group, and offer a sensible default the user can accept.

1. **Newsletters.** "Which newsletters should I read for you?" For each one, get a display name and the sender address(es). If the user is unsure of the sender, search their inbox for the newsletter name and show the senders you found for them to confirm. Make a short lowercase slug from the name (`forward-future`, `alphasignal`).
2. **Timezone.** An IANA name such as `Europe/Bucharest` or `America/New_York`. Suggest the one their messages or calendar imply, and ask them to confirm.
3. **Draft days.** Default: Monday, Wednesday, Friday.
4. **Main topic.** One sentence describing what they want to be known for on LinkedIn, from their own seat ("building AI agents as a small team, from the builder's seat"). This is the most important answer: LinkedIn rewards a consistent author topic, and every draft is filtered by it.
5. **Protagonists (optional).** Up to 5 of their own products, companies or client projects that can be the subject of a post ("what we learned building X"). A name and one line each.
6. **Word cap.** Default 220.

Then call `update_draft_playbook_settings` with exactly what the user stated or confirmed. Never fill a field the user did not confirm. Read back the saved settings in two or three lines, and offer to schedule the routine (see "Scheduling it" in SKILL.md).
