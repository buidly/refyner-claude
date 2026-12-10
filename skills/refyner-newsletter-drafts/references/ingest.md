# Ingest: save newsletter stories to Refyner

1. Search the inbox with the email connector for messages from the last 2 days from any sender in the playbook's `settings.newsletter_senders`. In Gmail syntax:
   `newer_than:2d (from:<sender1> OR from:<sender2> OR ...)`
2. For each message, build its message tag: `gmail:<messageId>` for Gmail, otherwise `email:<last 40 characters of the message id>`. Tags are capped at 50 characters. Use the same message tag for the lookup in step a and the capture in step d.
   a. Call `search_vault({ tag: "<message tag>", limit: 1 })`. If it returns any entry, skip the message: it is already saved.
   b. Read the full message body.
   c. Extract editorial stories only. Drop sponsor or "presented by" sections, ads, job boards, referral and "share" blocks, polls, footers and unsubscribe text. Skip one-line roundups ("Signals", "Quick hits", tool-of-the-day lists): keep only stories the issue explains in at least a paragraph. A single-essay issue is one story. Strip tracking parameters (`utm_*`, `ref` and similar) from links. If a story's only link is a tracking redirect, use the message link and write "Source: newsletter, no direct article link".
   d. For each main story (usually 3-8 per issue), call `confirm_vault_capture` with:
      - `entry_type`: `"note"`
      - `title`: `"<Newsletter name> · <YYYY-MM-DD> · <story headline>"`
      - `content`: the headline, then a 2-4 sentence gist in plain words, then `Source: <original article link>`. Max 3,000 characters.
      - `source_url`: the original article link if there is one, else the message link
      - `tags`: `["newsletter", "newsletter:<slug>", "<message tag>"]`
   e. A saved story marks the whole message as done for future runs, so finish every story of a message in the same run. If a save fails, retry it once; if it still fails, name the message and story in the summary so the user can rerun it.
3. Count stories saved and messages skipped from the actual `confirm_vault_capture` calls that returned `saved: true`. Never estimate. Cross-check with `search_vault({ tag: "newsletter", since: "<today>", limit: 50 })`: it should return at least the number you saved today.
