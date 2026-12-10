# Mesures et équilibrage

[GDD](../../GDD.md) > Mesures et équilibrage

> **Source unique** du suivi de ce sujet hors GDD : avancement, tâches et journal s'écrivent ICI, dans la copie principale.

## Décisions

**D725** (VQ-3 et VQ-9, § 17.1, § 15, réponses de l'utilisateur du 2026-11-05) : **questionnaire de fin de partie, par joueur.** Panneau facultatif (Échap = passer) après l'écran de statistiques : les **10 questions de § 17.1** + **3 générales** (partie trop courte / bien / trop longue, plaisir, lisibilité), notées de 1 à 5 ou « sans objet », + une note libre ; « sans objet » présélectionné quand le rapport le dit (aucun duel joué, pas de volcan, une seule faction). **Chaque joueur répond**, la réponse est envoyée au serveur et rangée dans le rapport sous son nom ; les spectateurs ne répondent pas (déduit). Écartés : impressions seulement dans `Auto_Journey_Retours.md`, une seule question ouverte, les 10 de § 17.1 + les 10 critères de § 19 (20 questions, trop long), exactement les 10 sans question générale.

**D729** (VQ-5, § 17.2, § 14.4, précise D422, réponse de l'utilisateur du 2026-11-05) : **un lanceur par lots minimal, dans ce dossier.** `match_batch.ps1` joue N parties IA contre IA sans fenêtre (graine, carte, niveaux, durée maximale), chacune écrit son rapport (D723), et un tableau récapitulatif donne gagnant, durée, avance à 10 / 20 min et retournements. Pas d'intelligence de tournoi (appariements, échelle de niveau) : elle reste à IA5. Matchs de factions après L0 des Légions ; d'ici là, des miroirs Aube contre Aube. Écartés : tout laisser à IA5, lanceur complet avec échange de places et statistiques par duo. Dossier : `PlaytestInProgress.md` (PT0 à PT8).

**D723** (VQ-1 et VQ-10, § 17.1, précise D508, réponses de l'utilisateur du 2026-11-05) : **rapport de partie sur disque.** À la fin de chaque partie **réelle** (solo, serveur de salon donc sur le PC de l'utilisateur en réseau, lots d'IA contre IA), l'enregistreur de statistiques de D508, étendu, écrit **un JSON et les échantillons en CSV** dans `Saved/MatchReports/` (secondes de jeu, jamais de temps réel : même graine et même configuration, même rapport) ; une partie arrêtée avant la fin écrit un rapport `Finished=false` avec sa raison ; les tests automatiques et les scénarios n'en écrivent pas (option `-MatchReport`) ; dossier purgé aux N derniers (N proposé à l'étape) ; **rien envoyé hors du PC**. Un script de lecture répond aux dix questions de § 17.1 avec les chiffres. Écartés : écran de statistiques seulement (rien de comparable entre parties), lecture des lignes de journal (fragile, sans dépenses ni durée de duel), rapport seulement si le chef coche « Enregistrer » au salon, toutes les parties tests comprises.

**D724** (VQ-2, § 17.1, précise D508 et D342, réponse de l'utilisateur du 2026-11-05) : **compteurs neufs, dégâts du héros seulement.** Héros (morts, durée morte, or de résurrection, XP par source, niveau et palier dans le temps, dégâts infligés et reçus, soins), duels (défis, accepté / refusé, issue, durée), dépenses par catégorie, armée par type, pertes du volcan, faction et gagnant ; les passages de palier de D508 sont faits. Les dégâts ne sont comptés que quand l'attaquant ou la cible est un héros : aucun compteur dans la boucle de combat (S3 / S4 à ~6 ms, D342). Écartés : dégâts de toutes les unités par type (après le prototype, à mesurer contre D342), seulement héros / mort / duel.

**D727** (VQ-4 et VQ-6, § 17.1, précise D217 et D315, réponses de l'utilisateur du 2026-11-05) : **la fiche de valeurs est générée depuis un registre.** `Tools/Data/ValueSheet.csv` déclare chaque réglage (où il vit : table + colonne ou constante de code ; état *pas codé* / *provisoire* / *réglé à l'essai* / *validé* ; question de § 17.1 servie) ; un outil lit les vraies valeurs et écrit `Valeurs.md`, et signale les valeurs absentes du registre (marqueurs « à régler » orphelins dans le code, mentions du GDD non couvertes) et celles qui ont dérivé. **Périmètre : tout** : chaque valeur « à régler en test » du GDD (~110 mentions), en ligne « pas codé » tant que son chantier ne l'a pas livrée. Le `REGLAGE:` d'un essai passe la ligne à « réglé à l'essai » (journal des réglages sans fichier de plus, déduit). Écartés : fiche écrite à la main (dérive), migrer d'abord les constantes de code en tables (chantier à part, après le prototype), fiche courte aux seules dix questions.

**D728** (VQ-7, § 17.1, précise D345, réponse de l'utilisateur du 2026-11-05) : **chiffre à côté de l'attendu du GDD.** Le script de lecture affiche chaque indicateur à côté de l'attendu écrit au GDD quand il y en a un (1v1 de 25 à 35 min D02 ; mort 2 à 6 % de la partie et retour 30 s + 8 s × niveau D25 ; offensive du héros ~5-6 unités standard § 18 ; héros ≈ 20 unités D26 ; parts d'XP D05 ; duel 30 à 90 s § 10.4), avec un signe « dans / hors plage » ; sans attendu, le chiffre est seul. **Le verdict reste à l'utilisateur** ; aucun seuil inventé, un seuil par indicateur est proposé puis choisi à l'étape (D345). Écartés : chiffres seuls, seuils vert / orange / rouge avec verdict automatique.

**D738** (§ 17.2, précise D729, réponse de l'utilisateur du 2026-11-05 soir) : **la séance d'essai du prototype (PT7) enchaîne les 5 scénarios d'affilée (~15 min : `playtest_hero_army`, `playtest_hero_death`, `duel_challenge`, `hero_xp`, `volcano`) puis les 3 parties.** Écartés : un scénario par question à la demande, seulement les 2 scénarios neufs avant les parties. Page : `Docs/Seance_Essai_Prototype.md`.

**D761** (§ outils, registre des valeurs, réponse du 2026-11-09 à `Q-valeurs-orphelins`) : **option A : de vraies lignes dans `Tools\Data\ValueSheet.csv`** pour chaque réglage chiffré des Sites sacrés, du Hold de l'IA, du moral et des biomes (Id, libellé, groupe, question, source `code`, fichier, expression du nombre, état `provisoire`, décision D, § du GDD) ; une ligne `note.<Fichier>` (source `ignore`, la Note dit pourquoi) pour ce qui n'est pas une valeur à régler (forme provisoire, libellés de `HOLGameNames.h`, lecteur audio). `make_value_sheet.py` régénère `Valeurs.md` et `Valeurs.csv` ; `quick_check -Parts values` doit repasser au vert. Écartées : B (une note par fichier), C (restreindre le marqueur, le contrôle deviendrait aveugle).

## Avancement

### Équilibrage et modes de jeu

- Durée de construction des bâtiments divisée par 2 (D557) : FAIT et DANS main (429b80746, ancetre verifie ; ARWEN-1345 2026-12-10 : Tools/Data/BuildingTypes.csv relu, Maison 10 s, camps et Moulin 12,5 s, Caserne et Champ de tir 20 s, Ferme 7,5 s) ; D557 est une demande de l utilisateur ; reste seulement a confirmer que le rythme lui convient en jeu
- Mode *Battlefield* : salon où l'on choisit ses armées et où l'on apparaît avec *(après le prototype, D416)*
- Mesures : PT0 dans main ; PT1 (C++) à vérifier ; PT3 et PT6 en tâche (bloqués par PT2) ; petits chiffres à chaque étape

## Tâches

- [B] {prio:240 wt:Glorfindel} (sans C++) Playtest PT3 `match_report.py` et PT6 `match_batch.ps1` : bloqués par PT2 (C++ de match) ; `PlaytestInProgress.md`.

## Journal

Détail daté, le plus récent en dernier.
Ancien journal (archivé tel quel) : [PlaytestInProgress.md](../../Docs/Archive/Journaux/PlaytestInProgress.md).
- ARWEN-1345 (2026-12-10 13:50, essais-1520, docs seulement) : D557 (duree de construction / 2) verifie a la lecture : 429b80746 DANS main, BuildingTypes.csv aux valeurs de la decision ; ligne Avancement mise a jour (plus de « commitee », reste la confirmation de l utilisateur en jeu).
