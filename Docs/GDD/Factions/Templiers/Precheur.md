# 13.7 Prêcheur de croisade *(D135)*

[GDD](../../../../GDD.md) > [Templiers](../Templiers.md) > Prêcheur de croisade

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI seulement ; les autres documents n'ont qu'un lien.

## Règle

  - ***Prêcheur de croisade*** *(D135)* (soutien) : **contingent** : toutes les croisades **grossissent en marchant** (des pèlerins rejoignent la colonne) ; c'est la valeur de cette commanderie. Favorise les cibles lointaines ; contre-jeu : intercepter tôt, tuer le Prêcheur de la colonne. **Recruté** : *Sermon*, effet de moral bref sur un groupe. ⚠️ Plafond commun avec le bonus des citadelles (D96) dans le plafond de croisade (D89).

## Valeurs actuelles (lues dans le code)

Valeurs provisoires du code au 2026-12-22 (« à régler en test » dans les fichiers) ; une valeur change à une seule ligne.

  - **Unité** (`Tools/Data/UnitTypes.csv:28`, ligne `CrusadePreacher`, nom affiché « Prêcheur de croisade », faction Templiers) : 80 PV, vitesse 740, rayon 60, coût 100 nourriture + 100 or, 25 s d'entraînement, 1 place de population, armure légère, attaque 0 (il ne fait aucun dégât), vision 3200, palier minimal 2. Il s'entraîne à la Chapelle (`Tools/Data/BuildingTypes.csv:13`, liste d'entraînement `CrusadePreacher`, avec Moine, Frère convers, Moine lumineux et Porte-étendard).
  - **Voie** (`Script/Specialization/HOLSpecUnlock.as:15`, `:39` ; D947) : le Prêcheur est une unité de la voie Foi, palier 2 ; sans la voie Foi choisie, la case reste grisée.
  - **Mesure** (`Source/HeroesOfLiberty/Simulation/HOLCrusadePreacherProcessor.cpp:25-40`, `HOLCrusadeSubsystem.cpp:415-422`) : chaque pas, pour chaque Prêcheur vivant (PV > 0, marqueur posé à la naissance : `HOLUnitSubsystem.cpp:831-834`), le sous-système de croisade ajoute le pas de temps au compteur de secondes du joueur. Mort, le compteur s'arrête où il est et ne redescend pas ; les pèlerins déjà acquis restent. Le code ne règle rien : il mesure.
  - **Bonus d'appel (D135)** (`Script/Factions/HOLCrusadeBonuses.as:27-28`, `:40-45`) : `SecondsPerPilgrim = 20`, `MaxPilgrims = 8`. Bonus = min(secondes vivant / 20 en entier, 8) : 1 pèlerin toutes les 20 s, au plus +8 (atteint à 160 s). Test `HOLCrusadeBonuses_Test.as:37-` : à 60 s tué, +3 et la croissance s'arrête.
  - **Plafond commun (D89, D96)** (`HOLCrusadeBonuses.as:79-82`, `Script/Factions/HOLCrusadeRules.as:22-37`) : le bonus du Prêcheur s'additionne à celui des citadelles (au plus +8) et à celui de la gloire dans un seul total, ajouté à la base de 6 par commanderie ; l'ensemble est coupé à 10 par commanderie, le surplus devient vétérance (D140). Place libre sous l'enveloppe = 10 - 6 = 4 par commanderie : à 1 commanderie, un Prêcheur à +4 suffit à remplir, le reste (jusqu'à +4 de plus) est de la vétérance ; à 4 commanderies, place libre 16 = Prêcheur +8 et citadelles +8, sans gloire.
  - **Sermon** (`Script/Specialization/HOLSpecEffects.as:15-17`, `:74-76`) : trois réglages, `hol.Spec.Faith.SermonMoralePercent` = 20 (%), `SermonSeconds` = 8, `SermonRadius` = 1000 ; la règle ajoute 20 % au moral de base d'une unité à moins de 1000 du Prêcheur. Aucun appelant n'est branché dans le jeu (seul le test la lit) et le réglage général `hol.Spec.Effects.Enabled` vaut 0 par défaut : le Sermon n'existe pas encore en partie.

### A valider

  - Le compteur de secondes compte le temps de vie du Prêcheur (« en marche » dans la règle), sans test de déplacement lu dans le processeur : un Prêcheur resté à l'arrêt près de la Chapelle ferait donc grossir la colonne autant qu'un Prêcheur en marche. Intention à confirmer (D135 dit « en marchant »).
  - Le compteur est par joueur, non par Prêcheur : deux Prêcheurs vivants comptent double (deux pas ajoutés par pas de temps). Intention à confirmer.
  - Les valeurs 20 s par pèlerin et 8 pèlerins au plus sont indicatives (« à régler en test », `HOLCrusadeBonuses.as:5`) ; aucune décision D ne les fixe.
  - Sermon : durée de 8 s et rayon de 1000 lus tels quels, unité du rayon non convertie ; le Sermon n'a ni bouton ni appelant, à brancher (liaison avec la liste prio:24 de `11_Technologies.md`).

## Décisions

**D947** (Templiers, le Prêcheur de croisade exige la voie Foi au palier 2, précise D133 et D683 ; `Q-preacher-voie-foi-1329b` = A, 2026-11-30, REPONSES-1200) : **le Prêcheur exige la voie Foi choisie au palier 2** (case grisée, infobulle « Voie Foi requise : à choisir au palier 2 ») ; un Templier qui prend Fer ou Pierre ne forme plus de Prêcheur. **Déjà dans main** : la branche `faramir-next-1329b` n'a aucun commit hors main, `HOLSpecUnlock::LaneOfUnit` / `TierOfLaneUnit` (`Script\Specialization\HOLSpecUnlock.as`) et son test traitent `CrusadePreacher` (palier 2, voie Foi), lu par `HOLCommandGridFace.as:99`. Aucune tâche.

## Avancement
- GLORFINDEL-2015c 2026-12-22 (branche glorfindel-ph-1240 inchangee, docs seulement, sans C++) : section « Valeurs actuelles (lues dans le code) » ajoutee (unite, voie Foi, compteur, bonus 20 s / 8 pelerins, plafond commun, Sermon non branche) avec quatre points « A valider » ; rapport Docs/Rapports/GLORFINDEL-2015c.md.

## Tâches

## Journal

Détail daté, le plus récent en dernier.
- 2026-12-22 20:5x GLORFINDEL-2015c (etape 6, aucun test : docs, rouge sans objet) : chapitre non commence choisi = Precheur.md (aucune ligne d'EtapeDefini.md sans essai, decision ni C++ : la section n'existe pas, voir rapport). Valeurs lues dans HOLCrusadeBonuses.as, HOLCrusadeRules.as, HOLCrusadePreacherProcessor.cpp, UnitTypes.csv:28. Reste : PelerinsArmes.md, Talents.md ; Sermon sans appelant.
