# claude-setup

Un marketplace di plugin per [Claude Code](https://claude.com/claude-code), con due plugin:

- `metodo`, **come** lavorare: un metodo generico per programmare con Claude. Si decide prima di
  costruire, si riproduce un bug prima di cercarne la causa, si fa la modifica più piccola che
  risolve tutto e si dice sempre cosa non è stato verificato.
- `strumenti`, **con cosa** lavorare: server MCP condivisi, a versione fissata, così chi usa il
  metodo ha anche gli stessi strumenti. Si installa a parte, solo se li vuoi.

## Le skill

| Skill | Quando parte |
|---|---|
| `grilling` | prima di costruire qualcosa con decisioni aperte: un giro di domande numerate, ognuna con la risposta consigliata |
| `diagnosing-bugs` | qualcosa è rotto, sbagliato o lento: prima un test che va rosso su quel bug, poi le ipotesi |
| `tdd` | codice nuovo con logica non banale: test prima, ciclo rosso-verde |
| `codebase-design` | quando si discute l'interfaccia di un modulo: vocabolario dei moduli profondi, e la scala prima di crearne uno nuovo |
| `domain-modeling` | glossario del dominio e decisioni registrate (ADR) |
| `documentation-and-adrs` | documentare decisioni e API |
| `verification-harness` | un progetto non ha modo di capire da solo se è verde o rosso: un comando di verifica, un pilota, un registro degli eventi |
| `project-setup` | scrivere il CLAUDE.md di un progetto, per intervista |
| `generate-and-review` | tutto ciò che è generato (immagini, icone, schermate, testi): specifica, generazione, controllo, al massimo 3 tentativi |
| `audit` | il rapporto su un intero repo: bug, rischi, codice da togliere. Non cambia il codice |
| `humanizer` | togliere da un testo i tic della scrittura AI |

In più un **hook** che a ogni messaggio aggiunge al contesto un promemoria breve: quale skill
usare e le regole del metodo. Stampa soltanto un testo
(`plugins/metodo/hooks/routing-reminder.json`), non esegue altro.

## Gli strumenti

| Server MCP | A cosa serve | Note |
|---|---|---|
| `chrome-devtools` ([Chrome DevTools MCP](https://github.com/ChromeDevTools/chrome-devtools-mcp), 1.14.0) | aprire e comandare un Chrome: navigare, cliccare, leggere console, rete e DOM, screenshot, tracce di performance. Per il debug delle web app | serve Node.js (`npx`). Parte con `cmd /c npx` perché su Windows `npx` lanciato direttamente non si avvia; su Mac e Linux, dove `cmd` non c'è, va tolto `"cmd", "/c"` dalla configurazione. Usa un profilo di Chrome suo, sempre lo stesso: un login fatto lì resta, ma può girare un solo Chrome alla volta fra tutte le sessioni aperte |

Per aggiungerne uno: una voce in `plugins/strumenti/.mcp.json`, sempre con la versione fissata, e
una riga in questa tabella. Se un progetto ha già lo stesso server nel suo `.mcp.json`, toglilo
da lì, altrimenti in quel progetto ne girano due.

## Installare

```
claude plugin marketplace add matteoem/claude-setup
claude plugin install metodo@claude-setup
claude plugin install strumenti@claude-setup
```

L'ultima riga solo se vuoi gli strumenti.

Poi una sessione nuova, o `/reload-plugins` in quella aperta. Le skill si chiamano
`metodo:grilling`, `metodo:diagnosing-bugs` e così via.

Su un PC di lavoro, prima leggi le regole aziendali sui plugin di terzi.

## I tre strati

Il plugin rende al meglio insieme a due `CLAUDE.md`:

| Strato | Dove | Cosa contiene |
|---|---|---|
| **Globale** | `~/.claude/CLAUDE.md` | come vuoi lavorare in tutti i progetti: lingua, commit solo su richiesta, la modifica più piccola, i test per costo. Parti da [`esempio/CLAUDE.md`](esempio/CLAUDE.md): copialo e adattalo |
| **Progetto** | `CLAUDE.md` nella cartella del progetto | i comandi, la verifica veloce e la suite completa con la loro durata, i dati che non si devono perdere. Lo scrive la skill `project-setup` |
| **Plugin** | skill e hook | come si fa ciascuna cosa |

Claude li legge tutti e tre. Dove il progetto dice una cosa diversa dal globale, vince il
progetto. Il promemoria dice "lancia la verifica veloce prima di dire finito": se il CLAUDE.md
del progetto non dice qual è, la regola non ha appiglio.

Due regole che dicono cose diverse sulla stessa cosa confondono Claude più di una regola che
manca: se il tuo `CLAUDE.md` globale ha già regole su test o commit, tieni una versione sola.

## Aggiornare

```
claude plugin marketplace update claude-setup
claude plugin update metodo@claude-setup
claude plugin update strumenti@claude-setup
```

poi `/reload-plugins`.

## Modificare

Per provare una modifica senza installarla: `claude --plugin-dir ./plugins/metodo`, e
`/reload-plugins` dopo ogni cambiamento. Prima di un commit: `claude plugin validate .`

## I PC di Matteo

`personale/CLAUDE.md` è la versione personale di `esempio/CLAUDE.md`. `personale/installa.ps1`
(Windows) o `personale/installa.sh` (macOS/Linux) mettono il suo import in cima a
`~/.claude/CLAUDE.md` e installano il plugin dalla cartella clonata, così un `git pull` basta ad
aggiornarlo. Quello che vale solo per un PC resta scritto sotto l'import, fuori dal repo. Gli
script cercano `claude` anche fuori dal PATH (`~/.local/bin`, l'estensione di VS Code).

## Licenze

Le skill scritte qui sono MIT ([LICENSE](LICENSE)). Quelle prese da altri autori tengono la loro
licenza: elenco e fonti in [THIRD_PARTY.md](THIRD_PARTY.md).
