# [À RÉPONDRE] Drain de vie du Nécromancien : quand, combien, sur qui (CELEBORN-1445)

Contexte : D679 (2) donne au Nécromancien un drain de vie en plus de l'affaiblissement et du ralentissement (D950, D964), sans chiffre. Le Nécromancien a 70 PV et 0 d'attaque (`UnitTypes.csv`) : il ne se soigne aujourd'hui d'aucune façon. Un lancer (case X, recharge 40 s, rayon 8 m, 8 s) pose déjà deux effets.
Blocage technique (brief_commun 3f) : le script ne sait ni lire les PV d'une unité, ni en retirer, ni en rendre (`HOLUnitScriptLibrary.h` n'expose que lieu, vivant, propriétaire, type, ennemis proches) ; la liaison à exposer est listée dans `Docs\Rapports\CELEBORN-1445.md` (TYPES_A_EXPOSER). Les valeurs ci-dessous se règlent donc dès que cette liaison existe ; elles seront lues par des cvar `hol.Necro.*`.

Options :
- A. Passif : toutes les 1 s, le Nécromancien vole 3 PV à l'ennemi le plus proche à 8 m ou moins et se soigne de 3 PV ; pas de bouton, pas de recharge. Cvar : `hol.Necro.DrainMode 0`, `hol.Necro.DrainHp 3`, `hol.Necro.DrainIntervalMs 1000`, `hol.Necro.DrainRangeM 8`.
- B. Troisième effet du lancer de la Malédiction (case X) : pendant les 8 s de la zone, chaque seconde, il vole 2 PV à chaque ennemi maudit (5 ennemis au plus, les plus proches) et se soigne de la somme (10 PV par seconde au plus, 80 PV par lancer, soigné jusqu'à son maximum de 70). Même recharge de 40 s, aucune case de plus. Cvar : `hol.Necro.DrainMode 1`, `hol.Necro.DrainHpPerSec 2`, `hol.Necro.DrainMaxTargets 5`.
- C. Capacité à part, nouvelle case de la grille : canalisation de 5 s sur UN ennemi visé à 8 m, 6 PV par seconde (30 PV au plus), recharge 30 s. Cvar : `hol.Necro.DrainMode 2`, `hol.Necro.DrainHpPerSec 6`, `hol.Necro.DrainChannelMs 5000`.
- Autre : à préciser.

Conséquences en jeu : A = le Nécromancien se soigne tout seul au contact des ennemis, peu visible, difficile à contrôler. B = un seul geste fait tout (affaiblit, ralentit, vole), le Nécromancien peut se refaire une santé en un lancer contre un groupe, aucune case ni touche à choisir (D1037 : X maudit, V lève). C = le joueur choisit sa cible, plus de contrôle, mais une case, une touche et un lot C++ de grille de plus (EHOLGridCommandKind).

Recommandation : B (un lancer, une recharge, comme D964 Q2 = A ; aucune case neuve, les valeurs tiennent en trois cvar).

Valeur par défaut codée : B (`hol.Necro.DrainMode 1`, `hol.Necro.DrainHpPerSec 2`, `hol.Necro.DrainMaxTargets 5`, une ligne chacune à changer) ; le défaut est posé avec la liaison C++, rien n'est codé en script tant que celle-ci manque.

Reponse (utilisateur, 2026-12-18 11:5x) : B = effet du lancer X de la Malédiction : 2 PV/s par ennemi maudit, 5 ennemis au plus, recharge 40 s (valeurs déjà codées et vues en jeu). Décision D1071 (Docs/GDD/Factions/LegionsNoires/Necromancien.md).
