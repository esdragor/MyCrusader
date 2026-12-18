# [A TRANCHER] Le gate compte les editeurs d'un autre projet (CHEF-V3-1330, 2026-12-15 13:40)

Contexte : seance AUTONOME, aucune question posee. A 13:36, les trois lancements de la vague 3 (ARWEN, ELROND, GALADRIEL, sans C++) ont ete refuses par `session_gate.ps1 -Phase Launch` :
« FAIL EDITEURS (CELEBORN-1320) : 5 UnrealEditor.exe ouverts pour un plafond de 3 ».
Ces 5 UnrealEditor.exe sont tous ceux de `C:\ShivaProject\Project...` (moteur `C:\UE\UE_5.8_AS_3`), ouverts a 12:24, 12:36, 12:49, 13:35 et 13:37. Aucun n'appartient a HeroesOfLiberty. Les editeurs de HeroesOfLiberty sont des UnrealEditor-Cmd.exe (Sauron, Celeborn, Faramir), que ce controle ne compte pas.
Le compte vient de `session_gate.ps1:265`, qui compte tous les UnrealEditor.exe de la machine.

Option A (defaut) : la regle reste telle quelle. Tant que plus de 3 editeurs sont ouverts sur la machine, quel que soit leur projet, aucun agent n'est lance. Le controle protege la memoire de toute la machine.
Option B : seuls les editeurs dont la ligne de commande contient `HeroesOfLiberty` ou `MyCrusader` comptent. Les editeurs d'un autre projet ne font qu'un WARN. Le changement se fait dans une tache d'outils, avec un test dans gate_test.
Option C : comme B, mais les UnrealEditor-Cmd.exe de HeroesOfLiberty (quick_check, scenarios) entrent aussi dans le compte.

Reponse (utilisateur, 2026-12-18 17:4x, par l'interface de choix) : « B : HeroesOfLiberty seul » : option B CONFIRMEE (deja appliquee par TOOLS-1505, 263b331ff). Decision D1078 (Docs/Sujets/OutilsEtProcessus.md).
Note : applique par defaut, TOOLS-1505, 263b331ff (option B : seuls les editeurs HeroesOfLiberty comptent, les autres en WARN nomme ; la valeur par defaut ecrite etait A, B appliquee sur ordre du lancement : a confirmer)
