# Guida agent — cercare e leggere le chat degli assistenti AI

Istruzioni per un agent che opera in una repo e vuole consultare le **chat
passate di quel progetto** (richieste, decisioni, contesto già discusso). Tutto
avviene da terminale tramite il comando `agent-chat-search`.

Sorgenti supportate: **Claude Code**, **GitHub Copilot** (VSCode), **OpenAI
Codex CLI**, **Google Antigravity** (CLI `agy`, app, IDE). Di default i comandi
cercano in *tutte* le sorgenti disponibili; restringi con `-s`/`--source`
(`claude`, `copilot`, `codex`, `agy`, `all`, o lista separata da virgole;
`antigravity` vale come `agy`). Ogni risultato mostra un tag
`[claude]`/`[copilot]`/`[codex]`/`[agy]`; i transcript dei **subagent** di Claude
Code (fixer/reviewer lanciati via Task, agent dei Workflow) sono taggati
`[claude:sub]`, quelli di Antigravity `[agy:sub]` — vedi §3-bis.

> Nota flag: i flag possono stare **anche prima** del sottocomando
> (`agent-chat-search -u list` == `agent-chat-search list -u`). Per cercare la
> parola letterale "list"/"read"/"current" esplicita il comando: `find list`.

> Nota copilot: i **prompt utente** sono estratti in modo affidabile; le risposte
> dell'assistente possono essere parziali (VSCode le salva in un delta-log di
> basso livello). Con `-f` includi ragionamento/tool.
> Nota thinking: con `-f` si cercano/mostrano anche i blocchi thinking (💭), MA
> **Claude Code di norma non ne salva il testo** nei transcript (blocchi vuoti,
> resta solo la firma): il ragionamento realmente ricercabile è quello di
> Copilot. Se in futuro il testo verrà persistito, `-f` lo coprirà da solo.

## 0. Precondizione (controlla sempre per prima cosa)

```bash
command -v agent-chat-search >/dev/null || echo "MANCANTE"
```

Se stampa `MANCANTE`, il tool non è installato: segui `SETUP.md` prima di
procedere. Non inventare comandi alternativi.

## 1. Da dove partire

Le chat sono legate alla **cartella di lavoro**. Lancia `agent-chat-search` **dalla
root della repo** di cui ti servono le chat: ricava da solo quali transcript
appartengono a questo progetto, **incluse le sottocartelle** (repo annidati di
un monorepo e worktree `.claude/worktrees/*`). Se stai lavorando *dentro* un
worktree o un sotto-repo, aggiungi `-u` per includere anche i progetti
**antenati** (es. la root del monorepo). `-a` spazia su **tutti** i progetti.
`--since 7d` / `--until <ISO>` filtrano per data di ultimo aggiornamento.

## 2. Elencare tutte le chat del progetto (id + titolo + data)

```bash
agent-chat-search list
```

Ogni riga è: `creata  aggiornata  <id-sessione>  Titolo  [sorgente]` (ordinate
per ultimo aggiornamento). Usa questo per **scoprire quali chat esistono** e
prendere l'`id` della chat su cui vuoi agire. Per tutti i progetti:
`agent-chat-search list -a`. I transcript dei subagent sono **nascosti** di
default (spesso superano 3:1 le sessioni vere): `list --sub` li include.

## 3. Cercare in tutte le chat del progetto

Cerca nel **contenuto** dei messaggi E nei **titoli**. Restituisce le chat
che matchano con titolo, `id` e snippet di contesto, dalla più recente.

```bash
agent-chat-search metadata refund item     # AND: devono comparire TUTTE le parole
agent-chat-search -o spedizione metadata    # OR: basta UNA delle parole
agent-chat-search "scrittura.*metadata"      # un solo argomento tra virgolette = regex
agent-chat-search -a bug shipping           # -a = cerca in tutti i progetti
agent-chat-search -f tool_name qualcosa     # -f = cerca anche dentro tool/ragionamento
agent-chat-search -s copilot spedizione     # -s = restringi la sorgente (claude/copilot/codex/agy)
```

Nota: **non esiste** un `list` filtrato per parola perché questa ricerca *è già
quello* — elenca le chat che contengono i termini, con il loro `id`.

## 3-bis. I transcript dei SUBAGENT (fixer, reviewer, workflow)

Le sessioni di Claude Code che orchestrano subagent (tool Task, Workflow)
salvano i loro transcript a parte, in `<sessione>/subagents/agent-*.jsonl`:
quella conoscenza (cosa ha fatto un fixer, cosa ha trovato un reviewer) è
indicizzata anche lei.

- **find li cerca di default**, taggati `[claude:sub]` e con l'id della
  sessione madre accanto; `--no-sub` li esclude (utile se inondano i
  risultati o per tornare ai tempi di prima: sono spesso 3× i file scanditi).
- **list li nasconde di default**; `list --sub` li mostra. Il "titolo" è la
  description del Task che li ha lanciati (dal `.meta.json`; per gli agent
  dei Workflow, che non ce l'hanno, la prima riga del prompt).
- **read li apre normalmente**, per prefisso d'id (`read agent-a4190f`) o per
  titolo; l'header e il `--json` riportano la sessione madre (`subagent_of`).
  Nella risoluzione per titolo le sessioni **principali hanno la precedenza**:
  i subagent entrano in gioco solo se nessuna principale matcha, quindi un
  `read <titolo>` che risolveva prima dei subagent continua a risolvere uguale.
- `current` non restituisce **mai** un subagent (la sessione corrente è per
  definizione una sessione principale).

```bash
agent-chat-search pinned-cwd               # trova anche nei subagent ([claude:sub])
agent-chat-search --no-sub pinned-cwd      # solo sessioni principali
agent-chat-search list --sub               # elenca anche i subagent (titolo = description)
agent-chat-search read agent-a4190f        # legge il transcript di un subagent
```

## 4. Individuare la chat giusta

Da `list` o dalla ricerca prendi il campo `id` (es.
`1452ba9e-36a9-4cfb-9b77-37b3ff24fc8d`). Per i comandi seguenti basta un
**prefisso univoco** dell'id (es. `1452ba9e`) o una **sottostringa del titolo**.

## 5. Cercare DENTRO una chat specifica

`read --grep` filtra i MESSAGGI che matchano (regex, case-insensitive; regex
invalida → letterale) e mostra il contesto in messaggi sopra/sotto:

```bash
agent-chat-search read 1452ba9e --grep "metadata" -B 2 -A 2   # 2 messaggi prima/dopo (default 1/1)
agent-chat-search read 1452ba9e --grep "metadata" --json      # per agent: i/who/text/match
agent-chat-search read 1452ba9e --role user                   # solo i messaggi dell'utente
agent-chat-search read -f 1452ba9e --grep "refund-request"    # cerca anche nei tool
```

Ogni messaggio esce numerato `[i/N]` e i buchi sono marcati con
"· · · (k messaggi omessi)"; con `--grep --role user` matcha solo l'utente ma
il contesto mostra entrambi. Per un filtro a RIGHE (non a messaggi) resta
valida la pipe: `agent-chat-search read <id> | grep -niC2 "x"`.

## 6. Leggere una chat intera in modo leggibile

```bash
agent-chat-search read 1452ba9e          # conversazione (user/assistant), in ordine
agent-chat-search read -f 1452ba9e       # include anche tool usati e relativi output
agent-chat-search read --md 1452ba9e     # esporta un .md pulito e lo apre in VSCode
agent-chat-search read 1452ba9e --last 30  # solo la CODA: ultimi 30 messaggi, numerati
                                     # [i/N] col buco marcato; componibile con
                                     # --grep/--role (si applica alla vista finale)
```

In contesto agent/non interattivo l'output va su stdout: catturalo direttamente
(`agent-chat-search read <id> > /tmp/chat.txt`) e leggilo.

## 7. La TUA session-id (per la convenzione del `.md` gemello)

```bash
agent-chat-search current          # in pipe stampa solo l'id; a terminale id + titolo
SID=$(agent-chat-search current)   # catturalo in una variabile
```

`current` restituisce la chat **più recente** del progetto = la sessione in corso
(è quella che si sta scrivendo proprio ora). Serve quando devi annotare l'id della
sessione corrente, es. nella sezione *Chat* del file `.md` gemello di un file di
codice. Niente più "prendi la prima riga di `list`".

## 8. Output JSON (parsing affidabile per agenti)

`list`, `find` e `current` accettano `--json` → niente codici colore, struttura
stabile da consumare a programma:

```bash
agent-chat-search list --json            # [{id, provider, title, created, updated}, …]
agent-chat-search metadata refund --json # [{id, provider, title, created, updated, matches:[{role, snippet}]}, …]
agent-chat-search current --json         # {id, provider, title, path, created, updated}
```

`created`/`updated` sono ISO-8601 (o `null` se non ricavabili).

## Riferimento rapido

| Obiettivo | Comando |
| --- | --- |
| Elencare le chat (date creazione+aggiornamento, id, titolo) | `agent-chat-search list` |
| Cercare (AND) | `agent-chat-search parola1 parola2` |
| Cercare (OR) | `agent-chat-search -o parola1 parola2` |
| Cercare con regex | `agent-chat-search "regex"` |
| Cercare in tutti i progetti | aggiungi `-a` |
| Includere i progetti antenati (monorepo/worktree) | aggiungi `-u` |
| Filtrare per data ultimo aggiornamento | `--since 7d` / `--until 2026-07-01` |
| Cercare anche nei tool/ragionamento | aggiungi `-f` |
| Escludere i subagent dalla ricerca (default: inclusi, tag `[claude:sub]`) | aggiungi `--no-sub` |
| Elencare anche i transcript dei subagent (default: nascosti) | `agent-chat-search list --sub` |
| Leggere il transcript di un subagent | `agent-chat-search read agent-<prefisso-id>` |
| Restringere la sorgente | aggiungi `-s claude\|copilot\|codex\|agy` |
| Cercare dentro una chat | `agent-chat-search read <id> --grep "x" -B 2 -A 2` |
| Leggere una chat | `agent-chat-search read <id>` |
| Leggere solo la coda di una chat | `agent-chat-search read <id> --last 30` |
| Auditare tempi/fasi di una sessione | `agent-chat-search read <id> -t` (orario locale per messaggio; durata nell'header) |
| Esportare in Markdown | `agent-chat-search read --md <id>` |
| Id della sessione corrente | `agent-chat-search current` |
| Output JSON | aggiungi `--json` a `list`/`find`/`current` |
| Help completo | `agent-chat-search -h` |
