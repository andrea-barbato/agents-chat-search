# agents-chat-search

## English

Full-text search and reading, from the terminal, of the chats of your AI coding assistants:
**Claude Code**, **GitHub Copilot** (VSCode), **OpenAI Codex CLI** and **Google Antigravity** (the
`agy` CLI, the app and the IDE).

The extensions search (when they do at all) only chat **titles**. This tool searches the
**content of the messages** (user + assistant, and optionally tools/reasoning) and can render a
whole conversation in a readable form.

The script detects the **current folder** and finds that project's chats in every source on its
own. Filter with `-s claude|copilot|codex|agy|all` (default: all). Where the chats are stored is
described in [SETUP.md](SETUP.md).

### Requirements

- Python 3 (standard library only, no dependencies)
- Linux / macOS (on Windows: WSL)

### Install

```bash
git clone https://github.com/andrea-barbato/agents-chat-search.git
cd agents-chat-search
./install.sh
```

`install.sh` copies the script to `~/.local/bin/agent-chat-search` and creates two symlinks:
**`chatsearch`** (the official short alias) and `claude-chat` (compatibility with the old name).
Or by hand:

```bash
cp bin/agent-chat-search ~/.local/bin/   # or another folder in your PATH
chmod +x ~/.local/bin/agent-chat-search
# short alias:
ln -s ~/.local/bin/agent-chat-search ~/.local/bin/chatsearch
```

### Usage

```bash
# LIST the current project's chats (created + updated dates, id, title)
agent-chat-search list
agent-chat-search list --sub                   # also subagent transcripts (hidden by default)

# SEARCH (default: current project + nested repos/worktrees, AND between words)
agent-chat-search metadata refund item         # AND: every word
agent-chat-search -o shipping metadata         # OR: at least one word
agent-chat-search "write.*metadata"            # one quoted argument = regex (invalid → literal)
agent-chat-search -a shipping bug              # -a = all projects
agent-chat-search -u something                 # -u = also ANCESTOR projects (e.g. the monorepo root)
agent-chat-search --since 7d something         # --since/--until = filter by last update
agent-chat-search -f tool_name something       # -f = also search tools/reasoning
agent-chat-search -s copilot shipping          # -s = narrow the source
agent-chat-search --no-sub something           # leave out SUBAGENT transcripts
                                               # (searched by default, tag [claude:sub])

# OTHER
agent-chat-search current                      # id of the most recent (running) session
agent-chat-search ... --json                   # machine-readable output (list/find/current)

# READ a whole chat (full id, id prefix, or part of the title)
agent-chat-search read 735becdb                # in the terminal (pager), conversation only
agent-chat-search read --md 735becdb           # export to .md and open it in VSCode
agent-chat-search read -f 735becdb             # also include the tools
```

Every search result shows the chat **title** (handy to find it again in the VSCode extension), the
session `id` and the matching snippets.

`agent-chat-search -h` for the full help.

To search **inside** one chat, `read --grep` keeps the matching messages with context above/below
(in messages) and numbers them `[i/N]`:

```bash
agent-chat-search read 735becdb --grep "metadata" -B 2 -A 2   # default: -B 1 -A 1
agent-chat-search read 735becdb --role user                   # one role only
agent-chat-search read 735becdb --last 30                     # only the tail (last 30 messages)
```

(piping `read <id> | grep -niC2 "x"` still works for a line filter)

### Documentation

- [SETUP.md](SETUP.md): installation and first setup (once). In Italian.
- [AGENT-GUIDE.md](AGENT-GUIDE.md): an operating guide meant to be handed to an agent: listing,
  searching, searching inside a chat, reading. In Italian.

### Notes

- The tool is **read-only**: it changes and indexes nothing and makes no network calls.
- Flags can also come **before** the subcommand: `-u list` == `list -u`. To search for the literal
  word "list"/"read"/"current": `find list`.
- Claude Code **subagent** transcripts (Task/Workflow, saved in `<session>/subagents/`) are
  indexed: `find` searches them by default with the tag `[claude:sub]` (leave them out with
  `--no-sub`), `list` hides them unless you pass `--sub`, `read` opens them by id (`agent-…`) or
  title (= the Task description). When `read` resolves a title, main sessions win (subagents count
  only if no main session matches).
- The "current project" includes subfolders: nested repos in a monorepo and worktrees
  (`.claude/worktrees/*`), whose slugs start with the cwd's. `-u` also includes ancestors (useful
  *inside* a worktree or sub-repo to see the root's chats). Chats without a title show as
  "(senza titolo)".
- The slug comes from the repo path: if you move or rename a folder, its chats end up under
  another slug.
- Exported `.md` files go to `~/.claude/chat-exports/`.

### ⚠️ Privacy

Your chats (`~/.claude/projects/`) can contain code, internal paths and secrets. **Never commit
them** to this or any other repo. Only the script is published here.

### License

MIT, see [LICENSE](LICENSE). Copyright (c) 2026 Andrea Barbato ([@andrea-barbato](https://github.com/andrea-barbato)).

---

## Italiano

Ricerca e lettura full-text, dal terminale, delle chat dei tuoi assistenti AI di
coding: **Claude Code**, **GitHub Copilot** (VSCode), **OpenAI Codex CLI** e **Google Antigravity**
(la CLI `agy`, l'app e l'IDE).

Le estensioni cercano (quando lo fanno) solo nei **titoli** delle chat. Questo
strumento cerca nel **contenuto dei messaggi** (user + assistant, e opzionalmente
tool/ragionamento) e sa renderizzare un'intera conversazione in forma leggibile.

Lo script rileva la **cartella corrente** e trova automaticamente le chat di quel
progetto in ogni sorgente. Filtra con `-s claude|copilot|codex|agy|all` (default:
tutte). Dove stanno fisicamente le chat è documentato in [SETUP.md](SETUP.md).

### Requisiti

- Python 3 (solo libreria standard, nessuna dipendenza)
- Linux / macOS (su Windows: WSL)

### Installazione

```bash
git clone https://github.com/andrea-barbato/agents-chat-search.git
cd agents-chat-search
./install.sh
```

`install.sh` copia lo script in `~/.local/bin/agent-chat-search` e crea due symlink:
**`chatsearch`** (alias corto ufficiale) e `claude-chat` (compatibilità col vecchio nome).
In alternativa, manuale:

```bash
cp bin/agent-chat-search ~/.local/bin/   # o un'altra cartella nel PATH
chmod +x ~/.local/bin/agent-chat-search
# alias corto:
ln -s ~/.local/bin/agent-chat-search ~/.local/bin/chatsearch
```

### Uso

```bash
# ELENCA le chat del progetto corrente (date creazione+aggiornamento, id, titolo)
agent-chat-search list
agent-chat-search list --sub                   # anche i transcript dei subagent (nascosti di default)

# CERCA (default: progetto corrente + repo annidati/worktree, AND tra le parole)
agent-chat-search metadata refund item        # AND: tutte le parole
agent-chat-search -o spedizione metadata       # OR: almeno una parola
agent-chat-search "scrittura.*metadata"         # arg singolo tra virgolette = regex (se invalida → letterale)
agent-chat-search -a shipping bug              # -a = tutti i progetti
agent-chat-search -u qualcosa                  # -u = anche i progetti ANTENATI (es. root del monorepo)
agent-chat-search --since 7d qualcosa          # --since/--until = filtro per ultimo aggiornamento
agent-chat-search -f tool_name qualcosa        # -f = cerca anche dentro tool/ragionamento
agent-chat-search -s copilot spedizione        # -s = restringi la sorgente
agent-chat-search --no-sub qualcosa            # escludi i transcript dei SUBAGENT
                                               # (cercati di default, tag [claude:sub])

# ALTRO
agent-chat-search current                      # id della sessione più recente (in corso)
agent-chat-search ... --json                   # output machine-readable (list/find/current)

# LEGGI un'intera chat (id completo, prefisso di id, o pezzo di titolo)
agent-chat-search read 735becdb                # nel terminale (pager), solo conversazione
agent-chat-search read --md 735becdb           # esporta .md e lo apre in VSCode
agent-chat-search read -f 735becdb             # include anche i tool
```

Ogni risultato di ricerca mostra il **titolo** della chat (utile per ritrovarla
poi nell'estensione VSCode), l'`id` di sessione e gli snippet che matchano.

`agent-chat-search -h` per l'help completo.

Per cercare **dentro** una chat specifica, `read --grep` filtra i messaggi che
matchano col contesto sopra/sotto (in messaggi) e li numera `[i/N]`:

```bash
agent-chat-search read 735becdb --grep "metadata" -B 2 -A 2   # default: -B 1 -A 1
agent-chat-search read 735becdb --role user                   # solo un ruolo
agent-chat-search read 735becdb --last 30                     # solo la coda (ultimi 30 messaggi)
```

(la pipe `read <id> | grep -niC2 "x"` resta valida per un filtro a righe)

### Documentazione

- [SETUP.md](SETUP.md) — installazione e configurazione iniziale (una tantum).
- [AGENT-GUIDE.md](AGENT-GUIDE.md) — guida operativa pensata per essere passata a
  un agent: elencare, cercare, cercare dentro una chat, leggere.

### Note

- Lo strumento è **sola lettura**: non modifica né indicizza nulla, non fa rete.
- I flag possono stare anche **prima** del sottocomando: `-u list` == `list -u`.
  Per cercare la parola letterale "list"/"read"/"current": `find list`.
- I transcript dei **subagent** di Claude Code (Task/Workflow, salvati in
  `<sessione>/subagents/`) sono indicizzati: `find` li cerca di default con tag
  `[claude:sub]` (escludili con `--no-sub`), `list` li nasconde se non passi
  `--sub`, `read` li apre per id (`agent-…`) o titolo (= description del Task);
  nella risoluzione per titolo di `read` le sessioni principali hanno la
  precedenza (i subagent contano solo se nessuna principale matcha).
- Il "progetto corrente" include le sottocartelle: repo annidati in un monorepo e
  i worktree (`.claude/worktrees/*`), i cui slug iniziano con quello della cwd.
  Con `-u` si includono anche gli antenati (utile *dentro* un worktree o un
  sotto-repo per vedere le chat della root). Le chat senza titolo compaiono
  come "(senza titolo)".
- Lo slug deriva dal path della repo: se sposti/rinomini una cartella, le sue chat
  risulteranno sotto un altro slug.
- I file `.md` esportati finiscono in `~/.claude/chat-exports/`.

### ⚠️ Privacy

Le tue chat (`~/.claude/projects/`) possono contenere codice, path interni e
segreti. **Non committarle mai** in questa o altre repo. Qui pubblichi solo lo
script.

### Licenza

MIT, vedi [LICENSE](LICENSE). Copyright (c) 2026 Andrea Barbato ([@andrea-barbato](https://github.com/andrea-barbato)).
