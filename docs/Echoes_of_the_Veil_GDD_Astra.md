# ECHOES OF THE VEIL
## Game Design Document (GDD) v0.1 e brief operativo per Astra

**Stato:** preproduzione  
**Titolo:** provvisorio  
**Genere:** Action RPG dark fantasy 3D, open world, online cooperativo  
**Piattaforme obiettivo:** web, iOS, Android  
**Approccio:** mobile-first

> **Legenda:** **[CONFERMATO]** scelta esplicita di Matteo; **[PROPOSTA]** idea discussa ma non approvata in dettaglio; **[APERTO]** decisione ancora da prendere. Non trattare le proposte come requisiti definitivi.

## 1. Visione

**[CONFERMATO]** Ispirazioni: Diablo (combattimento, loot e dungeon), World of Warcraft (mondo, classi, gilde), Dungeons & Dragons (narrazione, scelte e sviluppo del personaggio), Magic: The Gathering (sinergie e profondità strategica). Non si intende clonare nessuno di questi giochi.

Il gioco deve offrire esplorazione significativa, segreti, storie, crescita del personaggio, combattimento dinamico e cooperazione. La priorità emotiva del giocatore è scoprire un mondo ricco di storia, missioni e misteri.

## 2. Ambientazione e storia

**[CONFERMATO]** Dark fantasy + folklore e mitologie, con elementi di mondo dinamico.

**[PROPOSTA]** Secoli fa la **Frattura** ha separato il mondo mortale da quello delle antiche entità attraverso una barriera detta **Velo**. Ora la barriera cede: creature leggendarie ritornano, rovine e villaggi dimenticati riemergono. Le fazioni divergono su come reagire. Il personaggio è un **Risvegliato** capace di percepire anomalie del Velo, senza essere necessariamente un eroe predestinato.

**[PROPOSTA]** Le scelte influenzano storie personali e reputazione; eventi regionali e globali possono cambiare territori, NPC e missioni. Le conseguenze individuali non devono contraddire lo stato condiviso del server.

## 3. Mondo ed esplorazione

**[CONFERMATO]** Un vero open world 3D continuo, non una sequenza di livelli selezionati da menu. Libertà di attraversare insediamenti, foreste, montagne e rovine, trovare dungeon e incontrare altri giocatori.

**[PROPOSTA]** Costruire inizialmente una piccola porzione continua del mondo, estendibile nel tempo; streaming di settori e ottimizzazioni per smartphone. Prima area: villaggio, foresta, rovine, insediamento abbandonato e piccolo dungeon. Non confondere l'obiettivo di open world continuo con la necessità di costruire subito un continente.

## 4. Visuale, interfaccia e controlli

**[CONFERMATO]** Visuale ibrida 3D: isometrica orientabile per esplorazione e combattimento, con zoom e possibilità di avvicinarsi dietro al personaggio per immersione. Il gioco nasce per telefono e successivamente deve essere distribuibile su web, iOS e Android.

**[PROPOSTA]** Telecamera più distante durante gli scontri; joystick virtuale, abilità a schermo, interazioni contestuali e UI responsive. Sessioni fruibili anche in tempi brevi.

## 5. Combattimento

**[CONFERMATO]** Combinazione di tempo reale e tattica: movimento, attacchi, schivate, abilità e decisioni strategiche.

**[PROPOSTA]** Cooldown, risorse, posizionamento e sinergie di gruppo. Pausa/rallentamento tattico soltanto in contesti individuali che lo consentono; nel multiplayer il tempo rimane condiviso. Il sistema preciso non è ancora definito.

## 6. Razze e stirpi

**[CONFERMATO]** Combinare razze fantasy riconoscibili con razze originali, soprannaturali e creature insolite. Le razze non devono determinare rigidamente la classe, né essere intrinsecamente buone o malvagie.

### 6.1 Stirpi mortali

**[PROPOSTA]**

| Stirpe | Identità |
|---|---|
| Umani | Versatilità, regni e diplomazia |
| Elfi Crepuscolari | Magia antica e natura |
| Nani delle Profondità | Rune, metalli e città sotterranee |
| Ferini | Popoli umanoidi con tratti animali |
| Morvani | Stirpe mortale affine a morte, spiriti e conoscenze funerarie |

**[CONFERMATO]** Esiste una stirpe distinta legata alla negromanzia **e** una classe Negromante accessibile a più razze. **Morvani** è il nome provvisorio proposto per questa stirpe.

**[PROPOSTA]** I Morvani discendono da custodi del confine tra vita e morte, hanno cultura funeraria e conoscenze spirituali, ma non sono automaticamente malvagi né obbligatoriamente negromanti.

### 6.2 Stirpi maledette e soprannaturali

**[CONFERMATO]** Vampiri e licantropi devono essere presenti e significativi nel gameplay.

**[PROPOSTA]** Revenant, Dannati e Spettrali; vampiri con casate, poteri del sangue e debolezze alla luce; licantropi con forme umanoide, ibrida e bestiale e gestione della furia. Dettagli e compatibilità da bilanciare.

### 6.3 Stirpi del Velo

**[PROPOSTA]** Velati (anomalie), Echi (memorie), Sangueferro (rune), Senzavolto (mimetismo), Figli del Vuoto (spazio), Silvani (spiriti e natura). Elenco e disponibilità non definitivi.

## 7. Origine, classe e trasformazioni

**[CONFERMATO]** Separare **razza d'origine**, **classe** e **condizione soprannaturale**. Sistema misto: alcune identità soprannaturali sono selezionabili alla creazione, altre trasformazioni si acquisiscono in gioco con missioni, rituali o eventi.

Esempio: Elfo Crepuscolare + Negromante + Vampirismo.

**[PROPOSTA]** Trasformazioni come vampirismo, licantropia, corruzione del Velo o condizione spettrale possono modificare aspetto, abilità, limiti, reputazione e opportunità narrative. Le trasformazioni devono avere trade-off, non vantaggi assoluti.

**[APERTO]** Regole di compatibilità tra origini e condizioni, reversibilità, bilanciamento PvE/PvP e modalità esatte di selezione iniziale.

## 8. Classi e multiclassing

**[CONFERMATO]** Classe principale iniziale, possibilità di apprendere discipline secondarie e ottenere evoluzioni ibride, anche segrete. La classe non deve essere rigidamente vincolata alla razza.

**[PROPOSTA]** Classi di partenza: Guerriero, Mago, Ladro, Custode, Chierico, Negromante. Per il Negromante: Signore delle Ossa, Tessitore di Anime, Re dei Sepolcri come specializzazioni candidate.

**[CONFERMATO]** Le classi ibride segrete sono una caratteristica centrale. Alcune sono note tramite libri e NPC, altre del tutto nascoste; esistono anche discipline perdute da riscoprire. Scoperta attraverso esplorazione, maestri, missioni, rituali, competenze e artefatti. Non devono essere automaticamente più forti delle classi pure.

**[PROPOSTA]** Esempi di classi ibride:

| Combinazione | Evoluzione candidata |
|---|---|
| Guerriero + Negromanzia | Cavaliere della Morte |
| Mago + Ladro | Lama Arcana |
| Chierico + Negromanzia | Pastore delle Anime |
| Custode + Negromanzia | Druido della Putrefazione |
| Guerriero + Magia | Cavaliere Runico |
| Ladro + Occultismo | Predatore del Velo |
| Mago + Chierico | Teurgo |
| Negromante + Magia del Sangue | Emomante |

**[PROPOSTA]** Il primo riscopritore di una classe perduta può ricevere un riconoscimento narrativo, non un vantaggio competitivo permanente.

## 9. Morte e mondo degli spiriti

**[CONFERMATO]** Sistema **D con elementi di C**: morte ordinaria relativamente semplice, ma circostanze speciali possono portare temporaneamente il personaggio oltre il Velo, in un mondo spirituale esplorabile.

**[PROPOSTA]** Nella morte ordinaria: rianimazione da alleati o respawn, penalità temporanea, nessuna perdita permanente di livelli/equipaggiamento. Nel mondo degli spiriti: luoghi e passaggi invisibili ai vivi, spiriti, NPC defunti, segreti e missioni. Morvani, Negromanti e Chierici possono avere interazioni peculiari. Deve esserci sempre una via di ritorno ragionevole.

## 10. Multiplayer e mondo dinamico

**[CONFERMATO]** Mondo condiviso, cooperazione, gilde e dungeon di gruppo; non è richiesto costruire immediatamente un MMORPG massivo.

**[PROPOSTA]** Gruppi iniziali di 2-4 giocatori, boss cooperativi, hub sociali ed eventi regionali. Architettura pensata presto per la sincronizzazione online e la persistenza, anche se il primo prototipo può validare il gameplay in locale.

**[APERTO]** Modello di server, autorità, istanze, densità giocatori, PvP, economia, chat e anti-cheat.

## 11. Missioni e narrazione

**[CONFERMATO]** Esplorazione e storia sono prioritarie; evitare missioni ripetitive prive di contesto. Le scelte dovrebbero avere conseguenze significative.

**[PROPOSTA]** Quest dimostrativa **La Campana dei Dimenticati**: una campana suona in un villaggio dove il campanile è distrutto da secoli. Indagini, rovine, spiriti e possibili esiti differenti. Quest di esempio, non contenuto già approvato.

## 12. Progressione, equipaggiamento e loot

**[APERTO]** Il modello di progressione non è stato ancora scelto.

**[PROPOSTA]** Livello generale + competenze specifiche + talenti e abilità scoperte esplorando. Equipaggiamento ispirato al piacere del loot di Diablo: rarità, proprietà, artefatti e oggetti che modificano lo stile di gioco, non soltanto numeri. Sinergie tra abilità ed equipaggiamento possono richiamare la profondità strategica di Magic, ma **non è stato approvato un combattimento a carte**.

## 13. Direzione artistica

**[CONFERMATO]** Grafica 3D, atmosfera dark fantasy.

**[PROPOSTA]** Architetture antiche e gotiche, foreste inquietanti, rovine, creature folkloristiche e identità visiva delle stirpi. Privilegiare leggibilità e prestazioni mobile. Lo stile esatto (realistico/stilizzato) resta aperto.

## 14. Obiettivo tecnico e vertical slice

**[CONFERMATO]** Obiettivo finale web, iOS e Android; iniziare con una piccola esperienza realmente giocabile, non tentare subito il mondo completo.

**[PROPOSTA]** Vertical slice minima:

1. Una piccola area 3D continua con villaggio, foresta e rovine.
2. Un personaggio controllabile e una classe.
3. Telecamera ibrida e controlli touch.
4. Movimento, attacco, schivata e poche abilità.
5. Un tipo di nemico e un incontro significativo.
6. Un NPC con dialogo e una missione breve con una scelta.
7. Un oggetto raccoglibile, inventario ed equipaggiamento essenziali.
8. Salvataggio e caricamento.
9. Test di prestazioni su un telefono reale e nel browser target.

**[PROPOSTA]** Rinviare alla fase successiva la piena implementazione di razze, trasformazioni, classi segrete, multiplayer e mondo degli spiriti; predisporre però i confini architetturali per queste funzioni. Un prototipo single player non dimostra automaticamente la fattibilità del multiplayer: occorre un test di rete separato e precoce.

## 15. Roadmap indicativa

1. Fattibilità e selezione motore.
2. Architettura e progetto minimo avviabile.
3. Movimento e telecamera.
4. Prima area 3D e streaming/ottimizzazione di base.
5. Combattimento ed enemy AI.
6. NPC, dialoghi e quest.
7. Inventario, equipaggiamento e persistenza.
8. Test web/mobile e profiling.
9. Prova tecnica multiplayer con autorità e sincronizzazione.
10. Estensione della vertical slice e primi test di divertimento.

La sequenza è da validare, non una stima di tempi o costi.

## 16. Decisioni ancora aperte

- Motore (Godot, Unity, Unreal o altro) e toolchain.
- Stile grafico esatto e budget di produzione degli asset.
- Progressione e formula del combattimento tattico.
- Lista definitiva di razze/classi al lancio.
- Sistema di attributi, equipaggiamento e crafting.
- Regole precise delle trasformazioni e del multiclassing.
- Multiplayer: modello server, persistenza, scalabilità, PvP.
- Economia, monetizzazione, accessibilità, localizzazione.
- Target hardware minimo e obiettivi FPS/memoria/download.
- Dimensioni del team, budget e calendario.

---

# BRIEF OPERATIVO DA CONSEGNARE AD ASTRA

Assumi il ruolo di **Lead Game Developer, Technical Architect e Game Designer** per *Echoes of the Veil*.

Il GDD sopra è il riferimento iniziale. Distingui rigorosamente **[CONFERMATO]**, **[PROPOSTA]** e **[APERTO]**. Non inventare approvazioni e non cambiare gli obiettivi confermati senza spiegare le ragioni tecniche. L'obiettivo finale è un Action RPG dark fantasy 3D open world, cooperativo, mobile-first, distribuibile su web, iOS e Android.

## Prima consegna: NON scrivere ancora il gioco

Produci un documento tecnico decisionale con queste sezioni:

1. **Fattibilità e rischi**: punti difficili, dipendenze, rischi di browser/mobile, mondo continuo, networking e produzione contenuti. Distingui prototipo e prodotto finale.
2. **Motore grafico**: confronto motivato tra Godot, Unity e Unreal, con attenzione a export web/iOS/Android, prestazioni 3D, dimensione build, licenze/costi, tool e integrazione networking. Indica chiaramente ciò che va verificato su documentazione aggiornata.
3. **Architettura**: organizzazione del repository, scene, sistemi di gameplay, dati, quest, inventario, salvataggi, asset pipeline, networking e separazione tra client e server.
4. **Vertical slice**: perimetro minimo realizzabile, contenuti, esclusioni esplicite, test e criteri oggettivi di accettazione.
5. **Milestone**: sequenza di passi piccoli, dipendenze, deliverable verificabili, rischi e criteri di completamento.
6. **Prototipo multiplayer tecnico**: quando provarlo e quali assunzioni validare prima che l'architettura diventi costosa da cambiare.
7. **Decisioni da sottoporre a Matteo**: massimo 5 domande bloccanti, con raccomandazione e conseguenze di ogni opzione.

## Regole di collaborazione

- Prima presenta analisi, raccomandazione e piano; **attendi approvazione prima di implementare**.
- Non generare centinaia di file o migliaia di righe di codice in una sola risposta.
- Dopo l'approvazione, procedi per incrementi piccoli, eseguibili e testabili.
- Non dichiarare verificato ciò che non hai eseguito o testato.
- Esplicita assunzioni, limiti, dipendenze e compromessi.
- Progetta sistemi modulari, estendibili e manutenibili.
- Non introdurre nuove meccaniche senza motivazione e consenso.
- Non sacrificare l'obiettivo open world, ma raggiungilo per espansioni progressive.
- Mantieni il mobile come piattaforma di riferimento, senza trascurare la versione web.
- Fornisci istruzioni concrete per esecuzione e test quando si passerà al codice.

**Output richiesto adesso:** un piano tecnico realistico, non codice né un altro pitch narrativo.
