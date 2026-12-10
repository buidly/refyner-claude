# Drafting: newsletter stories to a LinkedIn draft

Goal: a post only this user could have written. The news is the trigger; their own experience is the substance. LinkedIn demotes generic AI news recaps (it classifies them as AI slop) and rewards a consistent author topic, so every draft stays inside the playbook's `main_topic`, told from the user's own seat. These rules come from Refyner's LinkedIn reach research (2026 studies plus real account analytics).

Search results return only a snippet. Whenever a step needs an entry's content (draft notes, stories, the user's notes), call `get_vault_entry({ id })` and read the full text. A snippet is never a source.

In the rules below, "the user" means the person whose playbook you loaded; write in their first person.

## Steps

1. Use the weekday and shape from the playbook. Do not compute the weekday yourself.
2. Call `search_vault({ tag: "newsletter", since: "<previous_draft_day_date from the playbook>", limit: 50 })`. If exactly 50 come back, the list may be cut off: also run the same search once per newsletter with `tag: "newsletter:<slug>"` and merge the results by id. If fewer than 5 entries come back in total, skip drafting and say so in the summary.
3. Draft memory: the playbook's `recent_drafts` holds the latest draft notes. From them take: theme, format, carousel, protagonist, opener, closing. Older notes may lack fields: treat a missing field as none or no. If the playbook says `already_drafted_today: true`, skip drafting (one draft per day).
4. Cluster the stories into themes. Drop any theme used by the last 2 drafts (if that drops all of them, keep the strongest and take a clearly different angle). For each remaining theme run `search_vault({ query: "<2-4 keywords, including one proper noun>", limit: 20 })` and count only hits NOT tagged `newsletter` or `newsletter-draft`: these are the user's own notes, saved articles, past posts and project notes. Pick ONE theme, ranked by:
   a. strongest overlap with those non-newsletter entries
   b. fit with the playbook's `settings.main_topic`
   c. covered by more than one newsletter (tie-breaker only; prefer an angle the big accounts are not writing about)
5. `get_vault_entry` on the 1-2 stories you will use and on every non-newsletter entry you might quote.
6. Shape: follow the playbook's `shape` for today (length, whether news is required, suggested visual, carousel alternation). Protagonist overlay (any day): if none of the last 3 notes had a protagonist other than none and the playbook lists protagonists, make one of them the subject ("what we learned building ..."), keeping the day's shape. Always stay at or under the playbook's `settings.word_cap`, even when that is under the character floor. A draft with an `[INPUT: ...]` line skips the character floor: do not pad.
7. Write a raw draft in the playbook's `settings.language`:
   - First-hand evidence (mandatory): at least one element from the user's own non-newsletter entries, something they built, decided, measured, broke, shipped, or heard from a customer or client. Quote or closely paraphrase the full entry text; never invent details. If no such entry exists for the theme, put exactly one bracketed line where the evidence belongs: `[INPUT: <one specific question, e.g. "what happened when you tried X?">]`.
   - News: at most ONE news fact as the trigger in the first three lines and at most one more as support, each traceable to a story read in step 5. At least 60% of the body is the user's own take and experience. One idea per post; never a multi-story roundup.
   - Hook: first line 10 words or fewer, whole hook within the first 140 characters. It contains "I" or "we" in a concrete situation, a specific number, or a named product, model or version, and any number, product, model or version must already appear in a story or the user's own entry. It states a point of view, never a headline.
   - Closing: (a) a one-line stance the user would defend in the comments, or (b) a specific question someone who has done the work can answer from experience ("Has anyone run X on a real codebase? What broke first?"). If the latest note's closing was a question, use a stance.
   - Paragraphs of 1-3 lines. Plain text. No emojis unless the user's voice uses them.
8. Banned in every draft:
   - Openers: "X isn't Y. It's Z.", "X is not X.", "The biggest story this week...", any question as the first line, and the opening structure (not just the words) of any of the last 3 drafts.
   - Phrases: "This week made that concrete", "Three things that stopped me this week", "Here's the thing", "Let that sink in", "game-changer", "in today's fast-paced world".
   - Closings: "Thoughts?", "Agree?", "What do you think?", "Where is your biggest ...?" survey questions, "comment X and I'll send...", any request for likes, shares or follows.
   - URLs in the post body, with no exceptions. Credit sources in words ("via AlphaSignal", "per Anthropic's release notes") and keep URLs in the `create_draft` sources. The post must make sense without anyone clicking.
   - Hashtags, except at most one that is a specific product or tool name central to the post, at the end. No generic tags.
   - Tagging people or companies for visibility. Tag only if the post is substantively about their work or they took part.
   - Em dashes and en dashes; use hyphens, commas, colons or periods.
   - Invented quotes, numbers, names, anecdotes or claims. If a fact is not in a story or the user's own entry, leave it out. The one `[INPUT: ...]` line is the exception: keep it verbatim and never answer it.
9. Call `refyne({ platform: "linkedin", text: <raw draft>, tone_hint: "Ignore 'professional tone' and 'include headline'. Return headline as \"\" and hashtags as []. Keep my first line as the hook. Stay at or under <word_cap> words. Do not add anecdotes, numbers or claims that are not in my text. Keep any [INPUT: ...] line exactly as written." })`. Use the refyned text. If refyne fails (for example the user has no voice profile yet), use the raw draft and say so in the summary.
10. Fact-check the refyned text against the full texts from step 5, sentence by sentence. Revert a sentence to the raw draft's wording only when it adds a fact, number, name or anecdote the sources lack; drop it only if the raw draft has no support for it either. Opinions stay when the facts under them are sourced. If this pass removes the only first-hand element, put back the raw first-hand sentence or the `[INPUT: ...]` line verbatim.
11. Clean up, then re-check against steps 6, 7 and 8:
    - the first line is always the raw draft's hook: delete any bold, title-like or duplicate line refyne put above or beside it
    - delete hashtags refyne appended, except the one allowed product tag
    - no bold or markdown formatting, no URLs, no em or en dashes
    - if over the word cap, shorten using the raw draft, keeping the hook, the first-hand element or `[INPUT: ...]` line, and the closing
12. Before saving, reread the draft as a senior practitioner in the user's field scrolling LinkedIn. If the first line wouldn't make them stop, or any sentence could appear in someone else's post, rewrite it until only this user could have written it. Rewrites still follow steps 6, 7 and 8 and add no new facts.
13. Call `create_draft` with:
    - `platform`: `"linkedin"`
    - `content`: the final text
    - `title`: `"<theme in 3-6 words>, from newsletters"`, prefixed `"NEEDS INPUT: "` if the content contains an `[INPUT: ...]` line, and suffixed `" | visual: <short idea>"` when the shape calls for an image or carousel (max 255 characters)
    - `sources`: the stories used, each `{ title, url, newsletter }`, where url is the story's `source_url`
    - `origin`: `"newsletter-routine"`
14. Call `confirm_vault_capture({ entry_type: "note", title: "Newsletter draft · <YYYY-MM-DD> · <weekday> · <theme>", content: "theme: <theme> | format: <builder-note|news-evidence|contrarian|framework> | carousel: <yes|no> | protagonist: <name|none> | opener: <first 6 words> (<shape, e.g. I + past verb + number>) | closing: <stance|question> | first-hand: <yes|needs-input> | suggested visual: <a screenshot, chart or one-panel diagram from the user's own work, or none> | suggested publish: <weekday> 15:00-17:00 <timezone>, stay 30 min to reply | sources: <story titles>", tags: ["newsletter-draft"] })` so future runs can rotate theme, format, opener and closing.
