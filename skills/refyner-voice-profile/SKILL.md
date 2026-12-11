---
name: refyner-voice-profile
description: Use when the user has just connected Refyner, asks about their Aura Voice, voice profile or what Refyner knows about them ("what do you know about me", "review my profile", "is my voice right", "improve my voice", "why does Refyner need this"), wants to set it up or redo it, or when get_voice_profile reports that no profile exists. Covers why Refyner keeps a profile, what a good profile captures, reviewing the current profile against how the user actually writes and suggesting improvements, drafting the profile from what is already known, and running the Aura Voice assessment. Requires the Refyner MCP server (https://refyner.me/api/mcp) to be connected.
---

# Refyner Voice Profile

The Aura Voice is the user's only Refyner profile. refyne and drafts use it to write in their voice. It comes from 25 assessment cards: 15 A/B choices and 10 statements rated 1-5. What the user knows (expertise, projects, opinions) lives in the second brain (the vault), not in the profile.

## Why Refyner wants a profile

When the user asks why, or when you first bring the profile up, say it in your own words, roughly:

"Refyner keeps two things about you. Your Aura Voice is how you write: how firm, how personal, how structured. It lets refyne and your drafts sound like you instead of like a generic assistant. Your second brain is what you know: what you saved, your projects and views. It lets research and drafts build on your own thinking. Nothing is saved without your OK."

## Check first

Call `get_voice_profile`. Its `source` says where the profile came from: `assessment` (the user answered the cards), `drafted` (an assistant drafted the answers and the user confirmed them) or `quick-set` (the user picked an archetype). If it reports no profile, go to "Offer once" below.

## What a good profile captures

Think of what Refyner knows about the user in six layers. Today only the Aura Voice is a structured profile; everything else lives in the vault as notes the user wrote or confirmed.

1. **Identity**: role, expertise, career. No structured field yet. Use only what the user states; if it is missing, offer to save it as a vault note with `propose_to_vault` (entry_type `note`, title "Identity").
2. **Voice DNA**: the Aura Voice, five style axes plus an archetype combo (details below). Be honest that the `voice` sheet (one-liner, signature moves, vocabulary, openers, closers) and `audience` are written per archetype combo, not per person. To capture how they personally write, suggest they save 3-5 of their own best posts to the vault as voice examples (tag `voice-example`).
3. **Beliefs**: only the user's stated positions on their professional topics, written or confirmed by them. Never infer a belief, and never record politics, religion, health or any other sensitive category.
4. **Experience memory**: the vault, what they built, tried and learned. Suggest saving key experiences that are missing.
5. **Brand strategy**: audience, goal, what they want to be known for, positioning. Not stored today. Ask the user these few questions (do not infer the answers) and, after they confirm, save the answers as one vault note titled "Brand brief".
6. **Context and boundaries**: topics never to mention, words they dislike, per-platform rules. Not stored today. Ask, and after they confirm, save the answers as one vault note titled "Boundaries".

Before saving a "Brand brief" or "Boundaries" note, check `search_vault` for an existing one and offer to update it (`update_vault_entry`) instead of saving a duplicate.

### Voice DNA in detail

Five style axes, each 0-100. `buckets` gives the word: `low` (45 or less), `balanced` (46-54), `high` (55 or more). Talk in words, never in raw numbers.

| Axis | Low reads as | High reads as | Evidence that moves it |
|---|---|---|---|
| stance | tentative: "it could be", hedges, lays out nuances | decisive: "here's the point", clear calls | hedged vs firm claims; qualifiers like "maybe", "I think" vs flat conclusions |
| relational_distance | detached: formal, "consider the following" | engaging: "you've probably seen this", talks to the reader | use of "you" and "we", questions to the reader, conversational vs presentation tone |
| structure | emergent: flowing prose, finds the shape while writing | organized: headers, numbered steps, planned outline | lists and sections vs paragraphs that build; signposting like "first, second" |
| affect_intensity | restrained: calm, "worth noting", facts speak | expressive: vivid words, visible enthusiasm | exclamation, strong adjectives and emotional words vs measured wording |
| self_disclosure | reserved: subject matter, objective examples | revealing: personal stories, what they learned | "I" stories and lessons from their own life vs case studies and research |

The archetype combo is a dominant plus a secondary out of 10: Sage (clear analyst), Ruler (standard setter), Hero (momentum driver), Creator (craft builder), Explorer (curious pathfinder), Magician (pattern flipper), Lover (aesthetic connector), Caregiver (grounding guide), Everyman (practical peer), Jester (sharp entertainer). It follows from the card answers, so it changes only by retaking or redrafting the cards.

Good evidence, best first:
1. Text the user wrote for an audience: their posts, articles, newsletters, emails, documents.
2. Their own messages in this conversation.
3. Summaries of them, including your memory and an assistant's notes. Weakest, because they describe the user instead of showing how they write.

Never collect: information about other people, and sensitive topics (health, politics, religion, sexuality, ethnicity, finances, family members). Leave them out even if the user's text contains them.

## Reviewing what Refyner knows

Use this when the user has just connected or asks about their profile or voice ("what do you know about me", "is my voice right", "review my profile", "improve my profile").

1. Call `get_voice_profile` (if there is no profile, use "Offer once" for the Voice DNA layer). Call `search_vault` for the other layers, e.g. "Brand brief", "Boundaries", their role and main topics.
2. Explain the Voice DNA in plain words, short:
   - the combo, e.g. "Sage with a Hero streak: clear conclusions, pushed toward action";
   - each axis as a word, e.g. "firm, talks to the reader, structured, calm, keeps personal life out";
   - the source: an assessment they took, a draft they confirmed, or a quick-set pick (axes are defaults for the archetype, not measured). The output has no confidence score: treat drafted and quick-set as less certain than an assessment, and say so.
3. Compare with how the user actually writes, using only this conversation and what they share with you. Use memory, past chats, project knowledge or uploaded writing only after you ask and the user explicitly says yes; never search them before that yes, and do not call other tools to gather information about the user.
4. Point out concrete mismatches, each with a short quote from the user's own text, e.g. "Your profile says reserved, but you wrote 'When I shipped my first product, I learned...'. That reads as revealing." If you have too little of their own writing to judge, say so and ask for a sample post or email.
5. Show the six layers compactly, one line each: what Refyner has, the gap, one suggested next action. For example:
   - Identity: nothing saved / role unknown / "Tell me your role and expertise and I'll save it as a note."
   - Voice DNA: drafted Sage + Hero / no examples of your own writing / take the assessment, and save 3-5 of your best posts.
   - Brand strategy: not stored / audience and positioning unknown / answer four short questions for a "Brand brief".
6. Pick next actions only from what exists:
   - Take or finish the assessment (`get_assessment_cards`, then `submit_assessment`): the sharpest Voice DNA fix.
   - Redraft (`draft_voice_profile`): replaces a drafted or quick-set profile. If they took the assessment themselves, it is refused unless they clearly ask to replace it (`replace_assessment: true`); explain that this overwrites their own answers.
   - Answer the tie-break (`submit_tie_break`) when a result returns a `tieBreakCard`.
   - Save a missing layer as a vault note with `propose_to_vault`, then `confirm_vault_capture`.
   - Fix or retag vault entries (`update_vault_entry`, `retag_vault_entries`) when what is saved is wrong or messy.
7. Never change anything without the user's confirmation. Show what would be saved, wait for a yes, then call the tool.

## Offer once

When the user has no profile, offer once, in plain words, and ask in the same breath whether you may also use what you remember:

"Want me to draft your Aura Voice? You can review it before I save it. May I also use what I remember about you and our past chats?"

Also mention they can take the assessment instead. If they decline the draft, drop it and do not ask again in this conversation. Do not raise the memory question again in later sessions unless the user brings it up.

## Drafting (only after the user says yes)

1. Call `get_assessment_cards`.
2. Answer each card the way you believe the user would. Rate each statement literally as written; Refyner applies any reverse scoring itself.
   - Without a yes to the memory question: use only what is already in this conversation and what the user tells you. Do not call memory, past-chat search or any other tool to gather information about the user.
   - Only if the user explicitly said yes: you may also search and read your memory of them, past chats, project knowledge and writing they uploaded. Never search any of these before that yes.
   - Prefer text the user wrote themselves (their own messages, posts, documents) over summaries of them.
   - Do not draft from information about other people, or from sensitive topics: health, politics, religion, sexuality, ethnicity, finances or family members.
3. Where you have no basis for a card, say so. Ask the user those specific cards, or pick the closer neutral answer (3 on a statement) and mark it as a guess.
4. Show all 25 answers compactly (card id, short question, your answer, guesses marked) plus one or two sentences on what the draft is based on, including whether you used memory or past chats.
5. Let the user change any answer. Only after they confirm, call `draft_voice_profile` with the answers, the `basis`, `confirmed_by_user: true` and `used_memory: true` if you used memory, past chats, project knowledge or uploaded writing.
6. If the result has a `tieBreakCard`, ask the user that one question and call `submit_tie_break` with their answer.

If the user already took the assessment themselves, `draft_voice_profile` refuses. Replace it only if the user clearly asks to, by passing `replace_assessment: true`.

## The assessment (the user answers)

Call `get_assessment_cards`, ask the 15 choice cards one at a time (A or B), then the 10 statements (1-5), and call `submit_assessment`. Handle a tie-break card the same way as above. A drafted profile can be sharpened at any time this way.
