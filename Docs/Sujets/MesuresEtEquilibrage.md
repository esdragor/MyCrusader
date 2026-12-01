# Mesures et équilibrage

[GDD](../../GDD.md) > Mesures et équilibrage

> **Source unique** du suivi de ce sujet hors GDD : avancement, tâches et journal s'écrivent ICI, dans la copie principale.

## Avancement

### Équilibrage et modes de jeu

- Durée de construction des bâtiments divisée par 2 (D557) : commitée, validation de l'utilisateur (à vérifier)
- Mode *Battlefield* : salon où l'on choisit ses armées et où l'on apparaît avec *(après le prototype, D416)*
- **Tests prioritaires du prototype et fiche de valeurs (§ 17.1, D217, D315), 2026-11-05 : dossier COMPLET ; PT0 FAIT dans Haldir (branche `maps`, commit 1191641, DANS main (fusionné avant les fusions groupées du 2026-11-13 soir)) : `Tools/Data/ValueSheet.csv` (196 lignes), `make_value_sheet.py`, `Valeurs.md` / `Valeurs.csv`, 30 tests Python verts, partie `values` de `quick_check` verte ; suivant PT1 (C++)** ; ordre : registre et fiche de valeurs `Valeurs.md` (Python, sans compiler, en tête), enregistreur de statistiques étendu aux dix questions (héros, duels, paliers, dépenses, volcan ; dégâts du héros seulement), rapport JSON + CSV sur disque, script de lecture avec l'attendu du GDD à côté de chaque chiffre, onglet « Héros et duels », questionnaire de fin de partie par joueur (10 + 3 questions), lanceur de lots IA contre IA (miroirs Aube en attendant les Légions), scénarios et séance d'essai type, clôture (PT0 à PT8) ; décisions numérotées D723 à D729 au GDD ; VQ-1 à VQ-10 TOUTES tranchées ; reste les petits chiffres (N rapports gardés, seuils, taille d'un lot), proposés à l'étape *(`PlaytestInProgress.md`)*

## Tâches

- [B] {prio:240 wt:Glorfindel} (sans C++) Playtest PT3 `match_report.py` et PT6 `match_batch.ps1` : bloqués par PT2 (C++ de match) ; `PlaytestInProgress.md`.

## Journal

Détail daté, le plus récent en dernier.
Ancien journal (archivé tel quel) : [PlaytestInProgress.md](../../Docs/Archive/Journaux/PlaytestInProgress.md).
