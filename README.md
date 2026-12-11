# Refyner for Claude Code

Turn Claude into a companion for your **[Refyner](https://refyner.me) second
brain**: research grounded in what you have already saved, capture new insights
with your confirmation, and turn the newsletters you read into LinkedIn drafts
in your own voice. This plugin bundles the Refyner MCP server and three skills
that teach Claude the workflows.

Requires a Refyner account: https://refyner.me

## Install

```
/plugin marketplace add buidly/refyner-claude
/plugin install refyner@refyner
```

Then connect your account once (OAuth):

```
/mcp
```

Select **refyner**, choose **Authenticate** and complete the browser sign-in.

## Skills

### `refyner-second-brain`

Activates when you research a topic or want to recall or save something:

- "Research context engineering, check my second brain too."
- "What have I saved about pricing?"
- "Save this thread to my second brain."

Claude searches your vault, reads the most relevant entries in full, combines
them with web research and says which points came from your second brain. When
you want to save something it shows a preview with duplicate checks and only
writes after you say yes.

### `refyner-newsletter-drafts`

Saves the stories from your email newsletters into your second brain and, on
the days you choose, writes one LinkedIn draft in your voice that leads with
your own experience. Drafts land in your Refyner app for you to edit and post.
Claude never sends, labels or deletes email and never publishes a post.

Setup (once):

1. Connect an email connector that can search and read your inbox (for example
   Gmail) next to the Refyner MCP server.
2. Ask: "Set up my newsletter drafts." Claude calls `get_draft_playbook`, sees
   it is not configured yet and asks for your newsletter senders, timezone,
   draft days, main topic, people or projects to feature, language and word
   cap. It saves them with `update_draft_playbook_settings`. Your settings and
   draft history live in Refyner, so every app you connect sees the same
   playbook.
3. Run it once: "Draft a LinkedIn post from my newsletters."
4. Optional: schedule it, for example "Every day at 07:00 in my timezone, use
   the refyner-newsletter-drafts skill." (Scheduled runs need the email and
   Refyner connectors available to the scheduler.)

### `refyner-voice-profile`

Activates when you want to set up or review your Refyner voice profile: take
the 25-card Aura Voice assessment in chat, or let Claude draft your answers from
the conversation and save them only after you confirm each one. Claude uses
memory or past chats only if you explicitly say yes. It can also review what
Refyner knows about you across six layers (identity, voice, beliefs,
experience, brand strategy, boundaries) and suggest what to add.

## Bundled skills and skills served by the server

The Refyner MCP server also serves these same three skills through the MCP
Skills extension (`skill://refyner/...`). Claude Code v2.1.331 and later can
load skills from MCP servers (public beta); older versions cannot, which is why
this plugin bundles copies.

Plugin skills are namespaced by plugin (`refyner:refyner-second-brain`), and
skills from an MCP server are namespaced by server, so on a recent Claude Code
you may see the same skill listed twice. Both copies have identical content and
point at the same tools, so either one works. To keep only the bundled copies,
add this deny rule to your settings (it hides only the server-served skills,
not the Refyner tools):

```json
{ "permissions": { "deny": ["Skill(mcp__plugin_refyner_refyner__*)"] } }
```

## Also available in ChatGPT and other apps

The same server works in any app that supports remote MCP connectors with
OAuth: add `https://refyner.me/api/mcp` as a custom connector (for example in
ChatGPT developer mode or Claude.ai Settings > Connectors) and sign in with
your Refyner account. In apps that cannot load skills, the newsletter
procedure is also returned by `get_draft_playbook`.

## What it does (transparency)

This plugin connects to `https://refyner.me/api/mcp`. Main tools:

- `search_vault`, `get_vault_entry`: search and read your saved knowledge (read only)
- `propose_to_vault`: preview a capture with duplicate detection (does not write)
- `confirm_vault_capture`: save an entry (after you confirm, or from a routine you set up)
- `get_draft_playbook`, `update_draft_playbook_settings`: read and change your newsletter routine settings
- `create_draft`: save a LinkedIn draft to your Refyner app (never publishes)
- `refyne`, `refyne_multi`, `get_voice_profile`: rewrite text in your voice
- voice assessment and usage tools

Every tool carries read only or destructive hints so Claude Code can ask before
writes. Authentication is OAuth; no API key is stored in this plugin.

Privacy policy: https://refyner.me/privacy. Terms: https://refyner.me/terms.
Support: support@refyner.me.

## Maintainers: syncing skills

The source of truth for the skills is `skills/` in the Refyner backend repo
(`buidly/marketing-agent`), which is also what the MCP server serves. After a
skill changes there, run from that repo:

```
integrations/claude-plugin/sync-skills.sh /path/to/refyner-claude
```

The script lives in the backend repo because the Claude plugin directory does
not accept scripts in plugins from unverified organizations.

It stages both skill folders (references included) in a temp folder, reapplies
the one Claude Code specific wording change (the `/mcp` sign-in step), and only
replaces the plugin's skills if every step succeeded. If that sentence changed
upstream it stops with an error and changes nothing. It refuses to run if the
source is this plugin. Then bump the version in `.claude-plugin/plugin.json`
(the single source of the plugin version) and open a PR. Check the result with
`claude plugin validate .`.

## License

MIT, Dragos Rebegea / Buidly
