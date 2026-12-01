# Mesures et équilibrage

[GDD](../../GDD.md) > Mesures et équilibrage

> **Source unique** du suivi de ce sujet hors GDD : avancement, tâches et journal s'écrivent ICI, dans la copie principale.

## Décisions

**D725** (VQ-3 et VQ-9, § 17.1, § 15, réponses de l'utilisateur du 2026-11-05) : **questionnaire de fin de partie, par joueur.** Panneau facultatif (Échap = passer) après l'écran de statistiques : les **10 questions de § 17.1** + **3 générales** (partie trop courte / bien / trop longue, plaisir, lisibilité), notées de 1 à 5 ou « sans objet », + une note libre ; « sans objet » présélectionné quand le rapport le dit (aucun duel joué, pas de volcan, une seule faction). **Chaque joueur répond**, la réponse est envoyée au serveur et rangée dans le rapport sous son nom ; les spectateurs ne répondent pas (déduit). Écartés : impressions seulement dans `Auto_Journey_Retours.md`, une seule question ouverte, les 10 de § 17.1 + les 10 critères de § 19 (20 questions, trop long), exactement les 10 sans question générale.

**D729** (VQ-5, § 17.2, § 14.4, précise D422, réponse de l'utilisateur du 2026-11-05) : **un lanceur par lots minimal, dans ce dossier.** `match_batch.ps1` joue N parties IA contre IA sans fenêtre (graine, carte, niveaux, durée maximale), chacune écrit son rapport (D723), et un tableau récapitulatif donne gagnant, durée, avance à 10 / 20 min et retournements. Pas d'intelligence de tournoi (appariements, échelle de niveau) : elle reste à IA5. Matchs de factions après L0 des Légions ; d'ici là, des miroirs Aube contre Aube. Écartés : tout laisser à IA5, lanceur complet avec échange de places et statistiques par duo. Dossier : `PlaytestInProgress.md` (PT0 à PT8).

## Avancement

### Équilibrage et modes de jeu

- Durée de construction des bâtiments divisée par 2 (D557) : commitée, validation de l'utilisateur (à vérifier)
- Mode *Battlefield* : salon où l'on choisit ses armées et où l'on apparaît avec *(après le prototype, D416)*
- Mesures : PT0 dans main ; PT1 (C++) à vérifier ; PT3 et PT6 en tâche (bloqués par PT2) ; petits chiffres à chaque étape

## Tâches

- [B] {prio:240 wt:Glorfindel} (sans C++) Playtest PT3 `match_report.py` et PT6 `match_batch.ps1` : bloqués par PT2 (C++ de match) ; `PlaytestInProgress.md`.

## Journal

Détail daté, le plus récent en dernier.
Ancien journal (archivé tel quel) : [PlaytestInProgress.md](../../Docs/Archive/Journaux/PlaytestInProgress.md).
