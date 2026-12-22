# 13.7 Talents des Templiers *(D101, D103, D104)*

[GDD](../../../../GDD.md) > [Templiers](../Templiers.md) > Talents

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI seulement ; les autres documents n'ont qu'un lien.

## Règle

L'arbre de talents du Grand Maître (quatre familles Croisade / Chevalerie / Trésor / Les Citadelles, 32 talents, 4 sceaux, 4 talents clés, rangées de 4 talents) est décrit dans [Grand Maître](GrandMaitre.md) (D101, D143 à D147, D197) ; la forme commune de l'arbre (rangées, sceau à 3, talent clé à 5, réserve libre, IA) est dans [Talents du héros](../../Systemes/09_LeHeros/Talents.md) (D103, D104, D105). Ce document ne recopie pas ces règles : il note ce que le code fait aujourd'hui de l'arbre templier.

## Valeurs actuelles (lues dans le code)

Relevé du 2026-12-22. Résumé : **aucun talent templier n'existe dans le code** ; le code ne connaît qu'un arbre de 3 familles x 8 rangées, celui de l'Ordre de l'Aube.

  - **Nombre de familles : 3, pas 4** (`Script/Talents/HOLTalentRules.as:16`, `const int FamilyCount = 3`, commentaire L7 : « les quatre familles des Templiers (D104) sont pour après le prototype » ; même constante côté C++ : `Source/HeroesOfLiberty/Simulation/HOLHeroSheet.h:143`). Le choix d'un talent (`HOLTalent::CanPick`, `HOLTalentRules.as:48-55`, et `HOLHeroTalent::CanPick`, `HOLHeroSheet.h:182-186`) refuse toute famille hors de 0 à 2 : la 4e famille templière (Les Citadelles) ne peut pas être prise. Rangées 2 à 9 (`HOLTalentRules.as:11-13`, 8 points par partie), sceau à 3 talents et talent clé à 5 (`:19-20`) : conformes à D103.
  - **Table des talents : 24 entrées, toutes de l'Aube** (`Tools/Data/Talents.csv`, 24 lignes de données, familles `Guardian` / `Captain` / `Champion`, décision D111 ; noms et effets repris dans `Script/Talents/HOLTalentNames.as:8-118`). Aucun nom de talent templier (*Appel fervent*, *Pèlerinage armé*, *Beauséant*, *Solde du Temple*, *Camp retranché*, *Marche forcée*, *Foule des pèlerins*, etc.) n'apparaît dans `Script`, `Tools/Data` ni `Source` : 0 talent templier sur les 32 prévus, 0 sceau, 0 talent clé.
  - **Héros templier = même héros que l'Aube** (`Tools/Data/Factions.csv:3` et `:10` : `Dawn_Hero` et `Templars_Hero` désignent tous deux le type d'unité `Hero`) : un joueur templier voit donc la fenêtre de talents de l'Aube (3 familles, noms de l'Aube), pas l'arbre du Grand Maître. Les capacités du héros templier (`Factions.csv:14`, `Templars_HeroAbilities`) pointent aussi sur `Hero`.
  - **Effets réellement codés** (`HOLHeroSheet.h:175-179`, `HOLHeroTalent::HasEffect`) : seulement la famille Capitaine de l'Aube, rangées 2, 3, 4 et 9 ; tous les autres talents, de l'Aube comme (a fortiori) templiers, sont « nommés, comptés pour les sceaux et les clés, mais sans effet » (D194), et l'infobulle le dit (« pas encore actif dans ce prototype », `HOLTalentNames.as`).
  - **IA** (`Script/Talents/HOLAITalent.as:138`, `MaxFamilies = 4` ; `:167-169`) : la table des archétypes connaît déjà les quatre familles templières (Croisade = tenir, Chevalerie = armée, Trésor = héros, Citadelles = tenir) pour répondre à un sceau repéré chez un adversaire ; c'est le seul endroit du code qui compte 4 familles. L'adaptation est désactivée par défaut (`hol.AI.TalentAdapt` = 0) et l'IA ne repère encore aucun adversaire (`ScoutedBuilds` renvoie une liste vide) : la table n'est jamais lue en partie.
  - **Ce qui existe déjà des effets du GDD templier, hors arbre** : le bonus de croisade du Prêcheur et le plafond commun (voir [Prêcheur de croisade](Precheur.md)), les contingents des commanderies (`Script/Factions/HOLCrusadeContingents.as`, `HOLCrusadeBonuses.as`). Aucun talent n'y est branché : les rangées de la famille Croisade (*Foule des pèlerins* +2 croisés, *Haltes de pèlerins*, *Grande procession*) n'ont aucun point d'entrée dans ces fichiers.

### A valider

  - Ordre de réalisation : l'arbre templier suppose (1) `FamilyCount` variable selon la faction (3 ou 4) côté script ET côté C++ (deux constantes jumelles, un test garde leur accord), (2) une table de 32 talents (`Talents.csv` n'a que la faction de l'Aube), (3) le choix du héros et de la fenêtre selon la faction. À confirmer : on code ces trois éléments ensemble (un lot, probablement avec du C++ pour `HOLHeroSheet.h`) ou on laisse le Templier sur l'arbre de l'Aube jusqu'au palier du jeu complet.
  - D104 dit « les Templiers gardent leurs 4 familles » ; le code prend pour acquis que les huit rangées ont toutes 4 talents, alors que l'avertissement du GDD (« risque d'une option dominante, à surveiller en test ») n'a encore aucun mécanisme de mesure. À confirmer : quel relevé de test sert à voir une option dominante.
  - Les valeurs du GDD (D143 à D147, D197 : +10 %, +15 %, +30 %...) sont toutes « indicatives, à régler en test » ; aucune n'est codée, donc aucune n'est encore à valider contre un code.
  - Table des archétypes de l'IA (`HOLAITalent.as:169`) : *Trésor* y est rangé avec le héros / duel (archétype 2, réponse du Champion), alors que la famille Trésor du GDD parle d'or de croisade, de *Compagnie franche* et de frères convers (économie). Le commentaire du fichier dit que le classement est « lu des noms » et date de la table validée du 2026-11-04, avant D145. À confirmer : Trésor = tenir / économie (archétype 0) ?
  - Comptes : `09_LeHeros/Talents.md` annonce 32 talents templiers (8 rangées x 4) ; `GrandMaitre.md` en détaille bien 32 (rangées 2 à 6 et 7 à 9, plus les 4 sceaux et 4 talents clés à part). Aucun texte anglais ni japonais n'existe encore : à prévoir avec la collecte de textes quand les talents seront codés.

## Avancement

- CELEBORN-2015d 2026-12-22 (branche celeborn-gdd-1240 inchangee, docs seulement, sans C++) : chapitre Talents.md cree, section « Valeurs actuelles (lues dans le code) » avec cinq points « A valider » ; resultat : aucun talent templier dans le code (3 familles, 24 talents de l'Aube).

## Tâches

## Journal

Détail daté, le plus récent en dernier.
- 2026-12-22 21:1x CELEBORN-2015d (aucun test : docs ; rouge sans objet) : Talents.md n'existait pas dans Templiers/ (seul Systemes/09_LeHeros/Talents.md, le chapitre de forme) ; fichier cree avec la section lue dans HOLTalentRules.as, HOLHeroSheet.h, HOLTalentNames.as, Talents.csv, HOLAITalent.as, Factions.csv. Chaine d'appel : HOLTalent::CanPick -> HOLHero::CanPickTalent (HOLHeroLibrary.cpp:182) -> HOLHeroTalent::CanPick (HOLHeroSheet.h:182), premier .cpp = HOLHeroLibrary.cpp : lecture seule, rien de modifie.
