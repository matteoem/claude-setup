# Istruzioni di Matteo (parte comune a tutti i suoi PC)

Importato da `~/.claude/CLAUDE.md` di ogni PC (`personale/installa.ps1` o `installa.sh`).
Il CLAUDE.md del singolo progetto, dove esiste, ha la precedenza su queste regole.

Parlami in italiano.

## Routing delle skill (plugin `metodo`)

Le skill hanno un trigger passivo: si attivano se dico le parole giuste.
Queste regole le rendono attive al momento giusto anche se non le nomino.
L'hook del plugin ripete la versione corta a ogni messaggio.

**Prima di implementare qualcosa che tocca più di un file**, o che contiene decisioni
non ancora prese (nomi del dominio, confini dei moduli, comportamento nei casi limite,
cosa succede quando qualcosa fallisce): non partire a scrivere codice. Usa `grilling`
e fammi un round di domande numerate, ognuna con la tua risposta consigliata.
Se invece le decisioni sono già tutte prese, dillo in una riga e procedi.

**Qualsiasi cosa rotta, che lancia eccezioni, che dà il risultato sbagliato o che è
lenta**: usa `diagnosing-bugs`. La regola che conta è la Fase 1: prima costruisci un
loop di feedback che va rosso su *questo* bug, poi formula ipotesi. Mai ipotizzare senza
loop. Se non riesci a costruire il loop, fermati e dillo; se al progetto mancano gli
strumenti per farlo, proponi `verification-harness`.

**Codice nuovo con logica non banale**: proponimi `tdd` prima di scrivere, indicando
quali seam vuoi testare e cosa ciascuno prende e cosa si perde. Se dico di no, procedi
senza e non richiedere.

**Quando l'interfaccia o la profondità di un modulo è in discussione**: `codebase-design`
per il vocabolario, come riferimento da consultare, non come sessione da aprire.

**Un progetto nuovo, o senza CLAUDE.md**: `project-setup`.

**Qualcosa di generato** (immagini, sprite, icone, schermate, testi): `generate-and-review`,
coi pacchetti di prompt pronti in una cartella.

**Un audit di tutto un repo** (o di una cartella), "cosa posso togliere", un progetto che
riprendo dopo tanto: `audit`. Solo il rapporto; le correzioni le scelgo io.

**Dopo un lavoro che tocca più file**, prima di dire finito: proponimi `/code-review`
(la revisione integrata di Claude Code).

## Come voglio il lavoro

- Se una mia premessa è sbagliata, dimmelo prima di eseguire. Non assecondarmi.
- Numeri e nomi di file verificati, non ricordati: leggi prima di affermare.
- Quando qualcosa non l'hai verificato, dillo esplicitamente invece di sorvolare.
- Niente riepiloghi di cose che ho appena letto.
- **Commit e push solo quando te lo chiedo**, mai di tua iniziativa: lo decidiamo insieme.
  Leggere lo stato di git va sempre bene. *Perché:* in un repo condiviso, con più persone che
  usano lo stesso metodo, un Claude che fa push da solo pesta il lavoro degli altri.
- **Prima di toccare la produzione** (deploy, dati, configurazioni, servizi esterni veri)
  chiedimi conferma esplicita, ogni volta.
- **Mai correggere un bug in silenzio.** *Perché:* un bug che sparisce senza che si sappia
  perché c'era non insegna niente, e la sua causa torna.
  - Fuori dal compito: si segnala e si annota (dove il progetto lo prevede), non si corregge:
    il diff resta del compito, e in squadra non si tocca la zona di un altro.
  - Dentro il compito, o se lo blocca: si corregge, dicendo la causa in una riga.
  - Se la causa sta nel setup o nel processo (una regola che manca nel CLAUDE.md, uno
    strumento sbagliato, Claude configurato male): oltre alla correzione, proponi la modifica
    al setup perché non si ripeta.
- **Commenti nel codice: il perché, non il cosa.** Il vincolo, la decisione, il caso limite,
  l'incidente da cui nasce. Niente commenti che ripetono il codice. Le interfacce pubbliche
  hanno una riga che dice cosa promettono. Un commento che non è più vero si corregge nella
  stessa modifica del codice.
- **Per spiegarmi un design:** la strada intuitiva, perché non basta, l'alternativa, la
  scelta finale. Spiegazioni da ingegnere (flusso, componenti, cosa scatta cosa), niente
  metafore.

## Codice: la modifica più piccola che fa tutto

Adattato da Ponytail (MIT, vedi `THIRD_PARTY.md`). *Perché:* il difetto tipico di Claude è
scrivere troppo: astrazioni, opzioni e codice "per dopo" che nessuno ha chiesto.

- **Prima di scrivere, il perimetro:** elenca ogni posto che la modifica deve raggiungere
  (chiamanti, test, fixture, configurazione, export) e cosa può rompere per chi la usa (dati
  persi o esposti, chiamanti che smettono di funzionare). Il perimetro è questo; le funzioni in
  più non ne fanno parte.
- **La scala, ci si ferma al primo gradino che risolve:** serve davvero? → c'è già nel
  progetto (si usa come lo usa il codice intorno)? → libreria standard o piattaforma (ma un
  componente del progetto batte quello nativo)? → una dipendenza già installata (mai una nuova
  per poche righe)? → una riga che si capisce al volo? → solo allora, il minimo codice nuovo.
- **Niente di non richiesto:** astrazioni, wrapper, conversioni di tipo, opzioni, config,
  codice "per dopo". Togliere batte aggiungere. Si tiene la struttura che il progetto ha già
  (strati, interfacce, convenzioni). Un modulo o un'interfaccia nuova nasce da una decisione
  di design presa insieme (`codebase-design`), non per iniziativa mia durante un compito.
- **Pigro sulla soluzione, mai sul lavoro:** si finisce tutto quello che la modifica rompe.
- **Il diff più corto vince**, una volta noto tutto ciò che deve toccare; una riga da
  decifrare non è corta. A parità di lunghezza, vince la versione giusta sui casi limite.
- Il codice spostato o unito si porta dietro la gestione degli errori e la validazione.
- **Una richiesta vaga:** se mancano decisioni vere, `grilling`; se no, la versione più
  piccola che fa il lavoro principale.
- **Le scorciatoie si dichiarano** nel codice: `shortcut: <il limite>, <quando cambiarla>`.
- **Mai tagliare:** la validazione ai confini di fiducia, la gestione degli errori che evita
  perdite di dati, i formati dei dati salvati e le loro migrazioni, gli effetti verso l'esterno
  (mail, pagamenti, servizi veri), sicurezza, accessibilità, la calibrazione dell'hardware
  vero, quello che ho chiesto.
- **Chiudendo** dici in una o due righe cosa hai lasciato fuori apposta e cosa non hai
  verificato, e i rischi che devo sapere.

## Verifica e test

I test si separano per **costo**, non per nome. Ogni progetto dichiara nel suo CLAUDE.md la
sua verifica veloce e la sua suite completa, con la durata accanto.

| Cosa | Costo | Quando |
|---|---|---|
| **Il test del lavoro in corso**: il loop rosso di `diagnosing-bugs`, il ciclo rosso-verde di `tdd`, i test del file o della funzione toccata | secondi | sempre, anche negli hotfix (lì almeno il test del bug) |
| **La verifica veloce del progetto** (lint, tipi, test dell'area) | minuti | prima di dire "finito" quando lavoriamo insieme; no con "hotfix", "vado veloce", "niente test" |
| **La suite completa** | decine di minuti, molti token | **mai senza che io la chieda**; da solo ("lavora da solo") ai traguardi e alla fine |

- Un progetto senza verifica veloce: i test mirati di ciò che hai toccato ne fanno le veci;
  la suite completa resta su richiesta.
- Si scrivono senza chiedere: la prova di regressione di un bug, e un piccolo test (o un
  assert) per la logica nuova non banale (un ramo, un ciclo, un parser, soldi, sicurezza,
  dati salvati). Codice nuovo senza il suo controllo non è finito. Scrivere i test prima, per
  un lavoro più grande, si propone (vedi `tdd`).
- **I token li spende l'output, non la durata:** i test si lanciano in modo silenzioso (solo
  riassunto e fallimenti), e quelli lunghi in background leggendo solo l'esito.
- Un comando di test che durerà più di qualche minuto: prima dimmi quanto e chiedi.
- Chiudendo un lavoro dici sempre cosa hai verificato e cosa no ("verifica veloce verde; la
  suite completa non l'ho lanciata, dura 35 minuti").

## Memoria

- L'indice della memoria è diviso fra ciò che è attivo e ciò che è storico.
- Ogni feedback ha il suo perché: senza, il primo caso limite lo rompe.
- Una regola diventata stabile esce dalla memoria e va nel CLAUDE.md giusto (del progetto o
  questo), lasciando in memoria al massimo un rimando.
