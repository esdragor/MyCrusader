# [PREPAREE, NON REJOUABLE JUSQU'A LA FUSION DE necropole-1400 ET AU BUILD DU LOT] E-necropolis_build : le joueur Legions pose la Necropole et en tire le Necromancien

STATUT : PREPAREE, NON REJOUABLE   (aucun lancement, aucun binaire, aucune capture ; jamais comptee prete, jamais [A ESSAYER])
GESTE: reel   (vrai clic sur un Paysan, touches A puis V, vrai clic gauche au sol pour poser, vrai clic sur la Necropole puis touche A ; aucune commande hol.Cheat.SpawnBuilding)
SON: sans objet   (aucun son de Necropole prepare)
branches: essais-1520 (scenario) ; regle lue sur necropole-1400

Regle lue (git show necropole-1400:Tools/Data/BuildingTypes.csv et UnitTypes.csv) : Necropolis (Necropole), Faction Legions, Age 0, BuildGridSlot 11 (touche V de AZER-QSDF-WXCV), Category Military, Cout Bois 150 + Or 100, BuildTime 30 s, Produces ("Necromancer"), MaxQueue 5. Necromancer (Necromancien) : Nourriture 90 + Or 60.

Pourquoi non rejouable : la ligne Necropolis n'existe que sur la branche necropole-1400 (pas dans main) et le binaire n'a pas ete reconstruit avec elle (lot groupe).
NON VERIFIE : la touche V (relire GetBuildCell apres fusion), la case 0 (touche A) de production, les chaines waitlog (copiees des scenarios House et Barracks : `Construction: slot 0 placed/finished Necropolis`, `Production: Necromancer of slot 0 done`), le clic au centre de l'ecran comme point de pose valide.
Ce qu'il faudra regarder (apres fusion et build) : fantome de la Necropole 12 m x 12 m a la souris, Bois -150 et Or -100 a la pose, Necropole finie, puis Necromancien sorti (Nourriture -90, Or -60), 3 captures `Tools\Scenarios\necropolis_build.look`.
Commande (a lancer SEULEMENT apres fusion + build) : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Arwen\Tools\Scenarios\play.ps1 necropolis_build -Root C:\Users\baudo\Documents\HeroesOfLiberty-Arwen` ; preflight d'abord : `preflight.ps1 necropolis_build -Root ...`. Duree : 2 minutes au plus. Reponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
