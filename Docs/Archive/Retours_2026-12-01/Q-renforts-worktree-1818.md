# [A REPONDRE] Q-renforts-worktree-1818 : depuis quel worktree jouer renforts_column ?

Contexte : la fiche Retours\E-renforts_column.md demande `-Root C:\Users\baudo\Documents\HeroesOfLiberty-Faramir` ; la branche renforts-1035 (celle de la colonne doree, branches: aube-cpp-0953, renforts-1035) est ABSENTE du worktree Arwen (session_gate -Phase Essay -Root Arwen = 2 FAIL le 2026-12-01 17:35).
Le gate refuse de rejouer tant que le -Root de la commande n est pas celui d un worktree qui contient la branche ; renforts_column reste LOGIQUE SEULEMENT (geste interne : hol.Cheat.Tier / hol.Cheat.Honor), jamais donne a l utilisateur.

Options :
- A : jouer depuis Faramir apres integration (renforts-1035 integree dans main, puis session_gate -Phase Essay -Root Faramir PASS, play.ps1 renforts_column -Hidden -Root Faramir). Aucun risque pour Arwen, mais il faut attendre l integration.
- B : fusionner renforts-1035 dans Arwen (git merge dans essais-1520, puis Tools\build.ps1, puis gate Essay -Root Arwen). Rapide, mais mele deux branches d essai et demande un build dans Arwen.
- C : Autre (a preciser).

Recommandation : A. Un essai se joue sur le build de main fusionne (regle 19) ; fusionner une branche dans le worktree d essais pour un seul rejeu ajoute un build et un melange de branches.

Valeur par defaut (appliquee) : renforts_column NON JOUE, statut de la fiche inchange (VU A L ECRAN du pre-vol FARAMIR-1035 du 2026-11-30, mais GESTE interne), aucune commande donnee a l utilisateur. Changer = une ligne : le -Root de la commande de E-renforts_column.md.
Réponse : A (l'utilisateur, 2026-12-01 vers 19:15, par AskUserQuestion) = D1027 ; reporté dans Docs\Sujets\OutilsEtProcessus.md.
