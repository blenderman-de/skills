# blenderman-de/skills

These skills follow the [Agent Skills specification](https://agentskills.io/specification) and therefore work in any compatible agent, including Claude Code, Codex and OpenCode.

## Installation

### Marketplace

```
/plugin marketplace add https://github.com/blenderman-de/skills
/plugin install site2vault@skills
/plugin install konzeptentwicklung@skills
```

### npx skills

```
npx skills add https://github.com/blenderman-de/skills
```

Pick individual skills and target agents:

```
npx skills add https://github.com/blenderman-de/skills --list
npx skills add https://github.com/blenderman-de/skills --skill site2vault -a claude-code -g
```

On Windows, `--copy` is worth it, because symlinks there require developer mode or admin rights:

```
npx skills add https://github.com/blenderman-de/skills --copy
```

Updating:

```
npx skills update site2vault
```

### Manual

Copy the contents of `skills/` to `.claude\skills\` inside the project, or to `%USERPROFILE%\.claude\skills\` to make them available in all projects.

## Skills


| Skills EN                       | Purpose                                                                                                             | Requirements                            |
| ------------------------------- | ------------------------------------------------------------------------------------------------------------------- | --------------------------------------- |
| [site2vault](skills/site2vault) | Fetch a sitemap, filter it, store pages as Markdown with YAML frontmatter, without routing content through the chat | Node.js (loads [defuddle](https://github.com/kepano/defuddle)), PowerShell, optionally Obscura |



German Skills 

| Skills DE                             | Zweck                                                                              | Voraussetzungen                        |
| ------------------------------------- | ---------------------------------------------------------------------------------- | -------------------------------------- |
| [konzeptentwicklung](skills/konzeptentwicklung) | Grobkonzept gegen die Quellen prüfen, Lückenliste, Ausarbeitung mit Quellenpflicht | Quellenordner nach site2vault-Struktur |


## Structure

```
skills/
  .claude-plugin/marketplace.json   Registry for /plugin
  skills/
    site2vault/
      SKILL.md
      site2vault.ps1
      site2vault.cmd
    konzeptentwicklung/
      SKILL.md
```

Flat under `skills/`, so that both installation paths find the same files: `npx skills` scans `skills/` automatically, `/plugin` reads the paths from `marketplace.json`.

## Adding a skill

Create a folder under `skills/` and put a `SKILL.md` in it with `name` and `description` in the frontmatter. For `npx skills` that is already enough. For the marketplace, add an entry in `marketplace.json` as well, either as its own plugin or as another path in the `skills` array of an existing plugin.

Helper scripts belong **in the skill folder**, right next to the `SKILL.md`, not in the repo root. Plugins are copied into a cache, so paths pointing to files outside the skill directory break after installation. A subfolder such as `scripts/` only pays off from around five files onwards.

## Validate and test skills 
```
node validate.js
npx skills add D:\dev\skills --list
```

## After changes

Run `/reload-plugins` in Claude Code, or, if problems persist, clear the cache and reinstall:

```
rm -rf ~/.claude/plugins/cache
```
