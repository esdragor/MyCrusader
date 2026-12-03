# [À ESSAYER] E-lay_brother_name : le nom et l'infobulle du Frère convers (ouvrier des Templiers) en français, anglais et japonais

STATUT : VU À L'ÉCRAN (les 6 captures lues ; langue changée par `hol.UI.Language`, pas par le menu)
GESTE: interne (sélection par `hol.Select.Type LayBrother last`, langue par `hol.UI.Language` ; le clic sur le Forum est un vrai clic `hol.Select.Click`, le survol de la case A est le curseur virtuel `hol.Mouse.Hover`)
SON: sans objet
branches: templiers-1520

Pré-vol (2026-12-02 22:57, agent ELROND-2230, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Elrond, scénario 517fcea9) : `preflight.ps1 lay_brother_name -Root C:\Users\baudo\Documents\HeroesOfLiberty-Elrond` PASS (47 s, 6 PNG).
PNG OUVERTS et vus (`Saved_Tests\Screenshots\WindowsEditor\HOL\` du worktree) :
- lay_brother_name_fr.png : bloc du bas « Frère convers », Vous, Points de vie 70 / 70, Attaque 5, Armure mêlée 1, Inactif ; 3 ouvriers bleus devant le Forum, celui du bord entouré du cercle de sélection.
- lay_brother_name_en.png : même bloc « Lay brother », Health 70 / 70, Attaque 5 · Armure mêlée 1 (les libellés de stats restent en français dans ce bloc, hors tâche).
- lay_brother_name_ja.png : même bloc, nom 助修士, 耐久力 70 / 70.
- lay_brother_tip_fr.png : Forum sélectionné, case A survolée, infobulle « Frère convers », 60 Nourriture, « Se défend bien ; collecte plus vite pendant une croisade ».
- lay_brother_tip_en.png : « Lay brother », 60, « Defends itself well; gathers faster during a crusade ».
- lay_brother_tip_ja.png : « 助修士 », 60, « 防御に優れる。十字軍の間は採集が速くなる ».
NON VÉRIFIÉ : le texte japonais n'est pas relu par un locuteur (nom « 助修士 » proposé, `Game.po` ja) ; les notes du panneau du scénario sont en français quelle que soit la langue ; le nom de l'infobulle sur la case est tronqué (« Frère conve », « Lay broth ») par la largeur de la case, pas par ce sujet ; le son n'est pas concerné.

Commande complète (règle 13, 2026-11-14) : chaque commande est écrite en entier, copiable telle quelle, jamais « même commande avec… ».
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Elrond\Tools\Scenarios\play.ps1 lay_brother_name -Root C:\Users\baudo\Documents\HeroesOfLiberty-Elrond`
Durée : environ 1 min. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
Revu ARWEN-1055 (2026-12-03 11:10, worktree Arwen, PNG du 09:49) : lay_brother_name_fr / en / ja OUVERTS et vus, noms bons (Frère convers, Lay brother, 助修士), rien de neuf ; statut inchange (GESTE: interne, SON: sans objet). ARWEN-1121 (11:24) : branche templiers-1520 NON ancetre de essais-1520 (le worktree Arwen n'a pas son tip) : la commande reste celle d'Elrond, session_gate -Phase Essay -Root Elrond a relancer avant de la donner.
