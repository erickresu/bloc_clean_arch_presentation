# Getting more out of AI coding tools

By **Erick Resurreccion**

Skills to install and habits to build when you code with an AI agent. The
commands here are for Claude Code, but most of these skills also work in Codex
and Cursor.

## Four words to know

| Word | What it is |
|------|------------|
| **Skill** | Instructions that teach the AI how to do something. It loads when a task matches, or when you type its command. |
| **MCP server** | Gives the AI access to outside tools or data. |
| **Hook** | A script that runs automatically at a set moment, such as after every edit. |
| **Plugin** | A package that can hold skills, MCP servers and hooks. |

## The flow

One skill for each step of the work:

| Step | Skill | What it does |
|------|-------|--------------|
| 1. Plan | grill-me | Interviews you until the plan has no gaps |
| 2. Build | ponytail | Writes only the code the task needs |
| 3. Polish the screens | unslop-anything | Finds and fixes UI that looks AI-generated |
| 4. Polish the text | humanizer | Rewrites AI-sounding English so it sounds like you |
| All the time | caveman | Keeps the AI's answers short |

## Install and use

Type each `/plugin` line as its own message in Claude Code.

### grill-me

Part of [Matt Pocock's skills](https://github.com/mattpocock/skills).

```text
/plugin install mattpocock-skills@claude-plugins-official
```

Type `/grill-me` and describe your idea. For a plan about code, use
`/grill-with-docs`, the version made for that.

### ponytail

[DietrichGebert/ponytail](https://github.com/DietrichGebert/ponytail) makes the
AI act like a lazy senior developer: reuse what exists, write less, and keep
validation, security and accessibility.

```text
/plugin marketplace add DietrichGebert/ponytail
/plugin install ponytail@ponytail
```

Type `/ponytail-review` to check your changes.

### unslop-anything

[erkamyaman/unslop-anything](https://github.com/erkamyaman/unslop-anything)
works on mobile apps, including Flutter, and on websites.

```text
/plugin marketplace add erkamyaman/unslop-anything
/plugin install unslop-anything@unslop-anything
```

```text
/unslop-anything review the login screen     score out of 24, no edits
/unslop-anything treat the login screen      fixes it, shows before and after
```

### humanizer

[blader/humanizer](https://github.com/blader/humanizer) edits writing, not code.

```text
/plugin marketplace add blader/humanizer
/plugin install humanizer@humanizer
```

Type `Humanize this:` and paste your draft under it.

### caveman

[JuliusBrussee/caveman](https://github.com/JuliusBrussee/caveman) cuts filler
from the AI's answers and leaves code unchanged.

```text
/plugin marketplace add JuliusBrussee/caveman
/plugin install caveman@caveman
```

Type `/caveman lite`, `/caveman full` or `/caveman ultra` to set how short.
Type `stop caveman` to turn it off.

## More to try

| Name | Good for | Note |
|------|----------|------|
| [superpowers](https://github.com/obra/superpowers) | Big features: brainstorm, plan, test first, debug, verify | Too much for small fixes |
| [context7](https://github.com/upstash/context7) | Up-to-date package docs | An MCP server, not a skill |
| [Flutter's official skills](https://github.com/flutter/agent-plugins) | Layout fixes, widget tests, routing | Made by the Flutter team |
| [frontend-slides](https://github.com/zarazhangrui/frontend-slides) | Web slide decks | Shows you styles to pick from |
| [impeccable](https://github.com/pbakaus/impeccable) | Design commands such as `critique` and `bolder` | Overlaps with unslop-anything, pick one |
| [i-have-adhd](https://github.com/ayghri/i-have-adhd) | Answer first, then numbered steps | Overlaps with caveman, pick one |

## Write your own

A skill is a folder with one text file, `SKILL.md`. The top says when to use it,
and the rest says how to do the work. This repo has three in
[`.claude/skills/`](.claude/skills/):

| Skill | What it teaches the AI | Try asking |
|-------|------------------------|------------|
| [bloc-feature](.claude/skills/bloc-feature/SKILL.md) | How this app builds a screen with BLoC | "Add a notes list screen" |
| [clean-architecture](.claude/skills/clean-architecture/SKILL.md) | Which layer code belongs in | "Is any code in the wrong layer?" |
| [flutter-tests](.claude/skills/flutter-tests/SKILL.md) | Which kind of test to write, and how | "Test the register page" |

Clone this repo, open Claude Code in it, and they are ready. The AI picks one
when the task matches, or you can type its name, such as `/bloc-feature`.

To write one for your project:

1. Do the task once with the AI, and correct it until the result is right.
2. Ask it to turn what you corrected into a skill in `.claude/skills/<name>/SKILL.md`.
3. Start a new chat, give it a similar task, and fix the skill where it went wrong.

**Skill or `CLAUDE.md`?** The AI reads `CLAUDE.md` in every chat, so keep it for
short rules that always apply. This repo's [`CLAUDE.md`](CLAUDE.md) tells the AI
to update the README whenever the code changes. Longer how-to steps belong in a
skill, which loads only when needed.

## Before you install

- **Check the source.** A plugin can run code on your machine. Look for hooks
  and scripts first, or ask your AI to read them and explain what they do.
- **Start with one or two.** Skills that control the same thing can conflict.
- **Stars show popularity, not quality.** Try a skill on a real task before you
  keep it.

## Habits that matter more than any skill

**1. Say the result, the limits and the proof you want.**

The first request for this app's login was "free auth api". That led to a mock
API that only accepted preset users, then a public demo API, and finally local
SQLite. A better request:

> Add register and login. Any email can sign up, accounts stay after a restart,
> and no API key is needed. Prove it with a test that registers, then logs in.

**2. Ask for the downsides before it builds.** "What are the limits of this
choice?" would have caught the preset-users problem before any code was written.

**3. Ask for proof.** "Is it really working?" should get you a test run, not a
promise.

**4. Plan big changes first.** Press Shift+Tab to switch to plan mode, and read
the plan before the AI starts.

**5. Correct it early.** You can send a message while the AI is still working.
Don't wait for it to finish the wrong thing.

**6. Write project rules down.** Run `/init` to create a `CLAUDE.md` file, and
keep it under 200 lines.

**7. Use a hook for rules that must never break.** `CLAUDE.md` is guidance. A
hook can block the action.

**8. Run `/clear` between unrelated tasks.** A focused chat gives better answers
and costs less.

## Learn more

- [Claude Code best practices](https://code.claude.com/docs/en/best-practices)
- [How Claude remembers your project](https://code.claude.com/docs/en/memory)
- [Permission modes, including plan mode](https://code.claude.com/docs/en/permission-modes)
