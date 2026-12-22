# Socle commun des factions

[GDD](../../GDD.md) > Socle commun des factions

> **Source unique** du suivi de ce sujet hors GDD : avancement, tâches et journal s'écrivent ICI, dans la copie principale.

## Décisions

**D678** (LQ-3 et LQ-7, § 16.1 et § 16.3, précise D227 et D483, réponses de l'utilisateur du 2026-11-04) : **socle technique multi-faction.** (1) **Rôles et surcharges** (LQ-7) : les types d'unités et de bâtiments gardent leurs noms ; une colonne `Faction` (défaut `Common` = toutes) sur les tables d'unités et de bâtiments filtre ce qu'une faction produit ou construit, comme celle des technologies ; une table de **rôles par faction** donne le travailleur (Paysan, Zombie), le héros et le centre de départ ; une table de **surcharges par faction** habille un type du socle (nom affiché, maillage, coût, temps). Écarté : une ligne de type dupliquée par faction (2 à 6 fois plus de lignes, l'IA et les tests devraient connaître chaque nom). (2) **Capacités des unités ordinaires** (LQ-3) : un petit cadre commun en Angelscript (D483), avec du C++ seulement pour ce qui touche à la simulation (rendre intangible, consommer un cadavre) ; écartés : tout en C++, ou attendre les capacités actives pour jouer Aube contre Légions.

**D779** (§ 13, Palier 3 G4, variantes de faction des rôles, précise D712 et D753, 2026-11-12, réponse du 2026-11-11 à `Q-palier3-g4-roles`, comme recommandé) : **option C : on garde la colonne `Faction` de `UnitTypes.csv`** (une variante = une ligne d'unité de sa faction dans le `Produces` du même bâtiment, filtrée par la grille, le serveur et l'IA) ; **une table de rôles (`Cannon`, `Gunner`) seulement si les variantes de Légions, Héritiers ou Templiers montrent un besoin de touche stable**. Dossier : `Palier3InProgress.md`.

**D849** (Factions, septième faction, 2026-11-18, séance de débat avec l'utilisateur) : une **septième faction, l'Illustre Théâtre**, est retenue **au stade du concept**. Fond : l'Allégresse (« tu choisis d'en rire ou d'en pleurer, mais tu avances ») ; costume : le théâtre. Elle **se fera après les six autres** (choix de l'utilisateur) : ni chantier, ni valeur, ni code d'ici là, et elle n'entre pas encore dans les tableaux du § 13.1. Signature : deux jauges (le Rire pour ce qui lui réussit, les Pleurs pour ce qui lui nuit), deux masques qui donnent chacun une posture et deux pouvoirs, et le retournement (une victoire change des Pleurs en Rire, une défaite du Rire en Pleurs). Tours : le Décor (faux bâtiments) et le Canular (pouvoir annoncé à blanc). Prix : à armée égale et sans pouvoirs, elle perd le combat. Concept complet et décisions de détail : `Docs/Concept_Faction_Theatre_2026-11-18.md`. Prochain numéro : D850.

> Note de lecture (découpage des docs, D849) : « Prochain numéro : D850 » est périmé ; le reste est valable.

**D920** (Templiers et Aube, la Chapelle est commune, précise D334 et D690 ; Q-chapel-faction = A, 2026-11-25 18:1x) : la colonne `Faction` de la ligne `Chapel` de `Tools\Data\BuildingTypes.csv` devient **`Dawn;Templars`** : l'Aube et les Templiers bâtissent tous deux la Chapelle ; le **Moine** reste filtré par sa propre colonne (`Dawn`), le **Frère infirmier** par la sienne (`Templars`). Un siège Templiers pose donc de nouveau la Chapelle (`IsBuildingOpenTo(Chapel)` vrai, que le repli sur l'Aube donnait par accident avant que `Factions.csv` ait des lignes Templiers) et y forme le Frère ; pas de Chapelle des Templiers à part (option B écartée), pas de Chapelle réservée aux Templiers (option C écartée). **Pas encore codé** (le classifieur avait refusé le défaut, c'était une décision de design) : une ligne de CSV, puis régénérer `Content\Buildings\BuildingTypes.uasset` depuis le CSV (éditeur, file de build vide), puis intégrer `spec-voie-1125m` au-delà de c32f6a0 (743e78f, 6cbbdbe, fc3b85f) ; ligne `[ ]` en tête de la file.

> Note de lecture (découpage des docs, D920) : « Pas encore codé » et « ligne `[ ]` en tête de la file » sont périmés : `BuildingTypes.csv` a déjà `Dawn;Templars` pour `Chapel` (la régénération de `BuildingTypes.uasset` et l'intégration de `spec-voie-1125m` n'ont pas été vérifiées).

## Avancement

### Notes de la file

- S4 (IA, après S1)
- Restes isolés

### GDD

- **Septième faction « l'Illustre Théâtre » (D849, 2026-11-18)** : concept complet et validé (fond : l'Allégresse, costume : le théâtre ; deux jauges Rire / Pleurs, deux masques, retournement, Décor, Canular) ; **en attente : se fera après les six autres**, ni chantier ni code d'ici là ; `Docs/Concept_Faction_Theatre_2026-11-18.md` (15 décisions, débat clos)

## Tâches

- [ ] {prio:110 wt:libre} (C++ : liaisons ; relu 2026-12-10) restent : (a) secondes depuis le PREMIER coup reçu par un bâtiment, pour l'IA (seul SecondsSinceHit, le dernier coup, existe) ; (b) lecture client du palier de faction et du Forum complet (HOLNomad::HasCompleteForum reste une règle script du serveur).
  - contexte (ligne parente) : S1 (premier pouvoir jouable, dans l'ordre)
- [x] {prio:112 wt:libre} (S2-a, C++ : Mass ; FAIT 2026-12-22 HALDIR-2245b, branche haldir-v3-2245 492ceab31, test vert au premier tir ; MUTATION DE CONTROLE FAITE 2026-12-22 23:28 HALDIR-2245c : test ROUGE VU, 39 fleches au lieu de 30, fleche 3 au pas 25 au lieu de 33, mutation annulee, git diff vide, test vert 23:32) les tirs de tour ne lisent pas le levier Rate du moral (test HeroesOfLiberty.BuildingShot.CadenceIgnoresMoraleRate : deux Archers a +30 pour cent de Rate dans la tour, volees de 3 fleches au pas exact de BuildingAttackInterval) ; Morale precede Combat dans DefaultGame.ini (L41 et L43, test HeroesOfLiberty.Morale.ProcessorRunsBeforeCombat vert)
  - contexte (ligne parente) : S2 (moral, D866, `Docs\Rapports\PLAN-MORAL-1120.md` ; sous-étapes 1 à 4 et 6a dans main)
- [x] {prio:113 wt:libre} (PERIMEE, verifie 2026-12-10 : RageMs n'est plus un champ du fragment de combat ; visuel, marqueurs et instances lisent l'effet de moral via HOLRageVisual::GetRageMs(Morale), HOLRageVisual.cpp:27, HOLInterpolatedInstancesProcessor.cpp:586) lectures restantes de RageMs
  - contexte (ligne parente) : S2 (moral, D866, `Docs\Rapports\PLAN-MORAL-1120.md` ; sous-étapes 1 à 4 et 6a dans main)
- [x] {prio:114 wt:libre} (PERIMEE, verifie 2026-12-10 : HOLHeroLibrary.cpp:404-422 lit le transform du pas de simulation et renvoie false chez un client, D891) GetHeroLocation lit une vue sans garde client
- [ ] {prio:116 wt:libre} (S3-a, C++ ; relu 2026-12-10) RESTE : valider le budget de 200 candidats par pas du tir de la tour de bois ; le scénario tower_wood existe et l'essai tower_wood_garrison est OK (2026-11-28).
  - contexte (ligne parente) : S3 (tir de la tour de bois, F8, branche integ-41, worktree Celeborn, plan `Docs\Rapports\CELEBORN-1122d.md`)
- [x] {prio:117 wt:libre} (PERIMEE, verifie 2026-12-10 : `HOLWallLine::WallTypes()` renvoie Palisade et StoneWall, Script/Buildings/HOLWallLineRules.as:470-476, test Test_WallTypesListsPalisade ; F9 portes et F10 murs suivis dans Fortifications.md) (S3-b, données + script) F5 palissade : la pose en ligne sert à la palissade et au mur de pierre ; suite -> Docs/GDD/Systemes/06_ConstructionEtBase/Fortifications.md
  - contexte (ligne parente) : S3 (tir de la tour de bois, F8, branche integ-41, worktree Celeborn, plan `Docs\Rapports\CELEBORN-1122d.md`)

## Journal

Détail daté, le plus récent en dernier.
- 2026-12-10 relevé suivi / code (relevé complet, étape 7b) : 2 cochées périmées (prio:113, prio:114), 3 réécrites (prio:110, prio:112, prio:116).
- 2026-12-22 23:20 HALDIR-2245b (prio:112 fait) : tirs de tour sans levier Rate, Morale avant Combat verifies par test (45 tests BuildingShot + Morale verts) ; branche haldir-v3-2245 492ceab31 ; reste : mutation de controle du nouveau test (jamais vu rouge).
- 2026-12-22 23:32 HALDIR-2245c : mutation de controle de HeroesOfLiberty.BuildingShot.CadenceIgnoresMoraleRate (492ceab31). Mutation dans HOLCombatProcessor.cpp (tir de tour : l intervalle BuildingAttackInterval divise par le Rate du moral du dernier occupant tireur). Build 27 s PASS ; test ROUGE VU 23:28 (Expected 30 arrows, was 39 ; arrow 3 left at step 25, cadence says 33). Mutation annulee (git checkout du fichier, git diff Source vide), rebuild 51 s PASS, test VERT 23:32. TEST_ROUGE_VU: oui. Aucun commit de code. Lancer un test seul : UnrealEditor-Cmd du moteur de l .uproject (registre, C:/UE/UE_5.8_HOL), pas UE_5.4. Sorties : Docs\Rapports\0-TEST-HALDIR-2245c-mut.txt et -green.txt.
