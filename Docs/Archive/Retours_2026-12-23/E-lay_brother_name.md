# [À ESSAYER] E-lay_brother_name : en Templiers, sélectionne un Frère convers puis ton Forum et survole sa case A ; le nom et l'infobulle sont en français, en anglais puis en japonais

STATUT : VU À L'ÉCRAN   (rendu hors écran du vrai jeu, les 6 PNG ouverts et vus par l'agent RECETTE-1155 sur main 1c9f6c563 ; rien joué à la souris par un humain)
GESTE: réel      (vrai clic gauche sur un ouvrier hol.Select.ClickUnit 0 puis sur le Forum, vrai survol de la case A hol.Mouse.Hover GridCell00, journal « Selection: LayBrother #1 of slot 0 (own) » puis « Selection: MainCentre » et « tooltip shown » ; réserve : la langue est changée par la commande hol.UI.Language, pas par le menu Options)
SON: non entendu   (lancé sans son : aucun son à juger ici)
branches: aucune      (ELROND-2230, D966, D1028 : déjà dans main)

Pré-vol (2026-12-21 12:03, agent RECETTE-1155, worktree C:\Users\baudo\Documents\HeroesOfLiberty-Sauron, HEAD détaché sur main 1c9f6c563) : `preflight.ps1 lay_brother_name -Root C:\Users\baudo\Documents\HeroesOfLiberty-Sauron` PASS (6 PNG, 6 notes, HUD overlap OK, sanity audit passed), binaire à jour (Get-StaleBinaryProblem vide à 11:59).
PNG OUVERTS et vus :
- lay_brother_name_fr : 3 ouvriers bleus + le héros devant le Forum, un ouvrier sélectionné (cercle blanc) ; bloc du bas « Frère convers », PV 70 / 70, Attaque 5, Armure mêlée 1 ; HUD en français.
- lay_brother_name_en : même scène, bloc « Lay brother », Health 70 / 70, « Melee armor 1 » ; HUD en anglais.
- lay_brother_name_ja : même scène, bloc « 助修士 », 耐久力 70 / 70 ; HUD en japonais ; aucune clé LayBrother brute.
- lay_brother_tip_fr : Forum sélectionné (cadre blanc), case A survolée (surlignée) ; infobulle « Frère convers », icône nourriture 60, « Se défend bien ; collecte plus vite pendant une croisade ».
- lay_brother_tip_en : infobulle « Lay brother », 60, « Defends itself well; gathers faster during a crusade ».
- lay_brother_tip_ja : bloc « 町の中心 » (Forum) ; infobulle « 助修士 », 60, « 防御に優れる。十字軍の間は採集が速くなる ».
Défauts vus en cherchant à le faire échouer : la case X du Forum affiche « Levée de » + « Coming soon » (en) et « Levée de » + « 近日公開 » (ja) : le nom français de la technologie GarrisonLevy (« Levée de la garnison », Tools\Data\Technologies.csv l.46) n'est pas traduit en anglais ni en japonais (aucune entrée GarrisonLevy dans Content\Localization\Game) ; la case W en anglais lit « Improved » (coupé) + « Coming soon ». Dans le bloc du Forum, la case A est trop étroite pour le nom (« Frère conve... », « Lay broth... »), l'infobulle donne le nom entier.
NON VÉRIFIÉ : la traduction de la case W en entier ; le son ; aucun humain n'a joué le geste.

CE QU'IL FAUT REGARDER (3 min au plus) :
1. Un Frère convers (ouvrier) est sélectionné : le bloc du bas dit « Frère convers » (puis Lay brother, puis 助修士).
2. Le Forum est sélectionné et tu survoles sa case A : l'infobulle dit le nom, le coût 60 nourriture et l'effet, dans la langue du moment.
3. Regarde la case X du Forum en anglais et en japonais : « Levée de » reste en français (défaut connu ci-dessus).

Commande complète (règle 13, 2026-11-14) : chaque commande est écrite en entier, copiable telle quelle.
Lancer UNE commande : `powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\MyCrusader\Tools\Scenarios\play.ps1 lay_brother_name -Root C:\Users\baudo\Documents\MyCrusader`
Durée : environ 1 min (le scénario dure environ 40 s). Réponse attendue : `OK`, `BUG: ...` ou `REGLAGE: ...`
Recette independante GLORFINDEL-0830 (2026-12-23 08:3x-08:44, main c2ed2d631, binaire a jour) : preflight lay_brother_name PASS (sanity OK, mur 247 s : WARN scenario trop long, a couper). 6 PNG OUVERTS et vus : name_fr = bloc 'Frere convers' PV 70/70 Attaque 5 ; name_en = 'Lay brother' ; name_ja = josyuushi (pas la cle LayBrother) ; tip_fr = infobulle de la case A du Forum 'Frere convers', cout 60 nourriture, 'Se defend bien ; collecte plus vite pendant une croisade' ; tip_en = 'Lay brother' + 'Defends itself well; gathers faster during a crusade' ; tip_ja = josyuushi + ligne d'effet en japonais. Defaut vu : cases W et X du Forum (Coming soon) en anglais, libelle chevauche la lettre de touche. Les infobulles suivent bien la langue (contredit le doute de RECETTE-1155). STATUT : VU A L'ECRAN (rendu hors ecran), aucun humain.

Reponse: OK (utilisateur, 2026-12-23 11:3x, REPONSES-1134 ; joue sur le worktree C:\Users\baudo\Documents\HeroesOfLiberty-Legolas, branche essais-2312 = main 07cb44620 (docs seuls depuis 71519eb76), binaire du 11:01, Get-StaleBinaryProblem vide ; pre-vol PASS d ESSAIS-2312 : Docs\Rapports\LEGOLAS-2312-preflight-lay_brother_name.txt du worktree Legolas)
