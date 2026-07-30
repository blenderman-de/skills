---
name: site2vault
description: >
  Ingests a website into a clean Markdown source folder with YAML frontmatter,
  using its sitemap plus Defuddle or Obscura, without the page content passing
  through the chat context. Use whenever the user wants to crawl, scrape, read,
  ingest or archive a website, client site or competitor site, when they give a
  URL and say "grab that page", "read the site", "what does it say", "get the
  sitemap", and for competitor analysis, content inventories, relaunch audits or
  pitch preparation. Also use to refresh an existing folder containing urls.txt
  or pages/. Deutsche Auslöser: Webseite einlesen, Kundenseite crawlen, Sitemap
  holen, "hol dir die Seite", "was steht da drauf", Quellenordner anlegen,
  Wettbewerbsanalyse, Content-Inventur, Relaunch-Audit.
compatibility: >
  Windows with PowerShell 5.1+ and Node.js for the bundled script.
  Cross-platform fallback via Defuddle CLI, see below.
---

# site2vault

Fetches website content into files. Analysis is another skill's job.

## Language

Answer and write files in the user's language. This skill file is English for
reach, that does not make the output English. Frontmatter field names, slugs and
file names stay as specified regardless of language.

## Core rule

**Never crawl into the chat.** Page content always goes to files first and is
then read selectively. A 40 page crawl must not fill the context window. Produce
summaries only after writing, and only from the files.

## Workflow

**Always pass `-Out` as an absolute path.** `-Out` is resolved against the
process's current directory, not the script's location. When this skill
invokes the script, its own working directory is not guaranteed to match
where the user expects the output, so a relative folder name can land in the
wrong place. Build an absolute path first, e.g.
`Join-Path (Get-Location) 'client-acme'`, and pass that.

### Step 1: build the URL list and agree on it

```powershell
.\site2vault.ps1 https://client.com C:\path\to\client-acme list
```

This only writes `client-acme\urls.txt`. Read that list, show the user a
condensed view grouped by path depth (not all 60 lines), and ask what is missing
or should go. Never start the full crawl unasked.

If no sitemap is found, write `urls.txt` by hand. Homepage plus main navigation
is usually enough.

Sitemap discovery already checks `robots.txt` first and only falls back to
`/sitemap.xml` if no `Sitemap:` entry is listed there. This matters for
multilingual or CMS-driven sites where the sitemap sits under a non-standard
path (e.g. `/de/technical/sitemap.xml`) — `robots.txt` is usually the
reliable source in that case, standard-path guessing is not.

### Step 2: crawl

```powershell
.\site2vault.ps1 https://client.com C:\path\to\client-acme use
```

Failure modes and response:

- many pages reported as "too little content" => JavaScript driven site, retry
  with `use-obscura`
- 403 or Cloudflare => ask the user whether to fall back to Firecrawl
- broken umlauts or accents in the output files => the source page declares a
  wrong charset, check that single page instead of rerunning everything

### Step 3: hand over

Report page count, skipped URLs and total word count. Then point out that the
user should fill the assessment column in `01_quellen.md`. Those notes outweigh
the page text itself during later analysis.

## Folder structure

```
client-acme/
  00_briefing.md      goal and context (written by the user)
  01_quellen.md       page index with an assessment column (filled by the user)
  urls.txt            filtered URL selection
  pages/*.md          one Markdown file per page, with frontmatter
```

Frontmatter per page: `url`, `title`, `nav_path`, `crawled`, `engine`, `words`,
`relevanz`, `notiz`.

## Read sparingly

Do not open every file for cross cutting questions:

```powershell
Select-String -Path .\client-acme\pages\*.md -Pattern "audience|positioning|references"
```

Read `01_quellen.md` first, then open only the pages that matter.

## Boundaries

- respect robots.txt, never set `-DelayMs` below 500
- login areas, staging and VPN content only with explicit user approval
- content stays local, no forwarding to third party APIs without asking
- if a folder is less than four weeks old, ask before recrawling

## Parameters

The script lives next to this file. Setup and full reference below.

| Short | Long | Effect |
|---|---|---|
| `list` | `-ListOnly` | URL list only |
| `use` | `-UseUrlFile` | reuse existing urls.txt |
| `obscura` | `-Engine obscura` | JavaScript rendering |
| `use-obscura` | both | rendering after selection |
|  | `-Include '/services'` | regex whitelist |
|  | `-Limit 30` | page cap |

## Setup

Node.js must be on PATH, it provides `npx` which runs Defuddle:

```cmd
winget install OpenJS.NodeJS.LTS
```

For JavaScript driven sites, put an Obscura binary from the GitHub releases on
PATH. Do not build it from source, the first build compiles V8 and takes very
long. The Docker image is an alternative.

If PowerShell refuses to run the script, allow it once per user:

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

The cmd wrapper bypasses this anyway via `-ExecutionPolicy Bypass`.

## Full parameter reference

| Parameter | Meaning |
|---|---|
| `-Site` | base URL of the site |
| `-Out` | target folder, created if missing |
| `-Engine` | `defuddle` (default) or `obscura` |
| `-Mode` | shorthand: `list`, `use`, `obscura`, `use-obscura` |
| `-ListOnly` | write urls.txt only |
| `-UseUrlFile` | reuse existing urls.txt |
| `-Limit` | page cap, default 60 |
| `-DelayMs` | pause between fetches, default 800 |
| `-Include` | regex, keep only matching URLs |
| `-Exclude` | regex, drop matching URLs |

Sitemap discovery goes through `robots.txt` first, then falls back to
`/sitemap.xml` and variants. Sitemap index files are resolved up to three levels
deep. If nothing is found, write `urls.txt` by hand and run with `use`.

## Non-Windows fallback

The bundled script is PowerShell. On macOS or Linux, reproduce the same output
manually and keep the folder structure identical:

```bash
curl -s https://client.com/sitemap.xml \
  | grep -oP '(?<=<loc>)[^<]+' \
  | grep -Ev '/(blog|tag|author|privacy|imprint)/' > urls.txt

mkdir -p pages
while read -r url; do
  slug=$(echo "$url" | sed 's|https\?://||; s|[/?]|_|g')
  npx --yes defuddle parse "$url" --md > "pages/${slug}.md"
  sleep 1
done < urls.txt
```

Add the frontmatter block yourself in that case, otherwise the konzeptentwicklung
skill cannot resolve source references.
