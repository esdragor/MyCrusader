# [À ESSAYER] E-forum_name : le bâtiment principal s'appelle « Forum » en français et en anglais, 町の中心 en japonais (plus « Centre principal » / « Main Center » / 本拠地)

STATUT : VU À L'ÉCRAN   (RECETTE-1950, trois PNG ouverts et vus ; essai d'affichage de nom, pas d'essai de geste)
GESTE: interne      (le scénario sélectionne le Forum par commande `hol.Select.*` ; rien à cliquer : le joueur regarde le bloc du bas)
SON: sans objet
branches: aucune      (seul main f8a7e39b compte)

Pré-vol (2026-12-02 19:49-19:50, agent RECETTE-1950, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Haldir, branche integ-152, main f8a7e39b, sans C++) : `preflight.ps1 forum_name -Root C:\Users\baudo\Documents\HeroesOfLiberty-Haldir` PASS (28 s, 3 PNG ; seul WARN : pas d'audit `Sanity:` dans le scénario).
PNG OUVERTS et vus (C:\Users\baudo\Documents\HeroesOfLiberty-Haldir\Saved_Tests\Screenshots\WindowsEditor\HOL\) :
- forum_name_fr.png : le Forum (grand bâtiment à quatre tours, drapeaux bleus) sélectionné ; le bloc du bas dit « Forum », « Vous », Points de vie 2400 / 2400, Vies 2 ; grille avec la case A « Paysan ».
- forum_name_en.png : même bloc, interface en anglais : « Forum », « You », Health 2400 / 2400, Lives 2 (pas « Main Center »).
- forum_name_ja.png : même bloc en japonais : 町の中心, あなた, 耐久力 2400 / 2400, ライフ 2 (pas 本拠地).
À noter à l'écran (hors sujet, vu en passant) : la case W de la grille du Forum (« Cloche d'alarme / Bientôt ») a son libellé qui chevauche la lettre W en français et en anglais (« Improved / Coming soon » en anglais, texte tronqué au-dessus de la case).
NON VÉRIFIÉ : le jeu n'a pas été joué à la main par l'agent (rejeu masqué) ; le changement de langue en jeu par le menu n'est pas essayé (le scénario change la langue lui-même) ; le nom du Forum dans les messages du fil, les infobulles et la minicarte n'est pas regardé.

Commande complète (règle 13, 2026-11-14) : chaque commande est écrite en entier, copiable telle quelle, jamais « même commande avec… ».
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\HeroesOfLiberty-Haldir\Tools\Scenarios\play.ps1 forum_name -Root C:\Users\baudo\Documents\HeroesOfLiberty-Haldir`
Durée : environ 1 min. Regarder : le bloc du bas (en bas à gauche) pendant que le scénario passe du français à l'anglais puis au japonais ; les trois notes du panneau le disent. Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`.
