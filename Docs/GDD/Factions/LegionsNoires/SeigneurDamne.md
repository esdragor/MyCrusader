# 13.3 Seigneur Damné *(D13)*

[GDD](../../../../GDD.md) > [Légions Noires](../LegionsNoires.md) > Seigneur Damné

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI seulement ; les autres documents n'ont qu'un lien.

## Règle

**Héros *(décision D13)* : LE SEIGNEUR DAMNÉ** *(nom temporaire)*

| Combat personnel | Commandement | Valeur stratégique |
|---|---|---|
| ★★★ | ★★☆ | ★☆☆ |

- **Rôle :** combattant de première ligne qui se nourrit de l'attrition et pousse son armée à l'offensive.
- **Kit RTS (pistes) :**
  - *Aura de terreur* : réduit le moral et l'efficacité des ennemis proches.
  - *Moisson* : se renforce à chaque mort autour de lui, alliée ou ennemie (cumuls temporaires).
  - *Sacrifice* : consomme une unité alliée ou un cadavre pour se soigner, ou fait exploser un cadavre en dégâts de zone.
  - *Relève impie* *(D53, nom temporaire)* : **passif**. Chaque mort dans une zone autour du Seigneur a une **chance de se relever de son côté**. Seules les unités vivantes ou mortes-vivantes peuvent se relever : jamais le siège, ni les bâtiments. **Jamais les héros** *(D57, cohérent avec D37)*. **Unité relevée *(D54, D55)* :** l'unité se relève **sous sa forme de base** (un Arbalétrier mort se relève en Arbalétrier, sans les améliorations de son ancien propriétaire, avec un visuel mort-vivant), en **serviteur temporaire** (~30-45 s), hors population, nombre plafonné. Chance et plafond à régler en test.
  - **Unités emblématiques et d'élite *(D56)* :** elles se relèvent **telles quelles** (un Chevalier Vertueux en Chevalier Vertueux). **Pas de modèle mort-vivant par unité :** l'état « relevé » passe par des **FX et une teinte** communs (shader, particules), appliqués au modèle d'origine. ⚠️ Vigilance : face aux Héritiers du Feu, chaque serviteur relevé est une unité d'élite ; la chance et le plafond devront peut-être être pondérés par le coût de l'unité.
  - **Déblocage *(D42, D53)* :** niveau 1 : *Aura de terreur* + *Moisson* (son identité) ; niveau 4 : *Sacrifice* (plus de décisions, et plus de cadavres disponibles) ; niveau 7 (hors prototype) : *Relève impie* ; niveau 10 : *Grande Moisson* *(D57)*.
- **Kit de duel :** style **agressif à drain de vie**. Pression constante, soin en frappant, mais exposé aux ripostes.
  - **Kit *(décision D122)* : « Le Boucher », saturer, drainer, recommencer.** Parade commune (D119) +
    - Passif : chaque coup **draine** un peu de PV.
    - ***Enchaînement*** : deux coups rapides, puis un coup final **annoncé**. Lancé pendant la recharge de la parade adverse, il sature la défense ; le coup final reste ripostable.
    - ***Frappe dévorante*** : attaque forte annoncée qui draine ~50 % des dégâts infligés.
    - ***Rage nécrotique*** : ~6 s de cadence et de drain accrus, mais le Seigneur **subit plus de dégâts** (exposition voulue, fenêtre pour une *Sentence* adverse).
    - Ultime de duel (niveau 10) ***Faim des damnés*** : ~8 s pendant lesquelles tous ses coups drainent fortement et ses attaques fortes ne peuvent plus être interrompues (elles restent annoncées).
  - Face au Juge (D121) : quand le Seigneur entre en rage, le Paladin tient, accumule ses Fautes et le punit. Synergies : *Festin* (chaque coup ajoute un cumul de *Moisson*), *Curée* (drain doublé sous 50 % de PV adverse). Valeurs à régler en test.
- **Contraste avec le Paladin-Commandant :** l'agresseur contre le riposteur. Chaque duel entre les deux factions du prototype repose sur la lecture de l'adversaire : frapper ou laisser venir.
- **Lien avec les cadavres :** il est le premier consommateur de la mécanique de faction.
- **Victoire en duel *(D35)* :** le corps du héros vaincu relève un *Champion damné* temporaire (~45 s, puissance plafonnée) et la *Moisson* est portée à son maximum.
- **Capacité ultime (niveau 10) *(D36, D55)* : *Grande Moisson*.** Zone annoncée ; les unités ennemies ordinaires sous ~25 % de PV y sont **exécutées**, la *Moisson* passe au maximum et le Seigneur se soigne à chaque exécution. Ces morts déclenchent *Relève impie* normalement : l'ultime nourrit le passif sans le dupliquer. Elle achève ce que la bataille a commencé (identité « attrition »). Contre : retirer ses unités blessées de la zone avant l'impact. Valeurs à régler en test.
  - *Remplace* *Marée des damnés* (D36), qui faisait doublon avec *Relève impie* (D54).
- **Arbre de talents *(D112)* : les trois Rites.** Pendant des Serments de l'Aube : chaque famille décide **à quoi servent les morts** du champ de bataille (cadavres, D86). Choisir un Rite, c'est choisir ce que rapporte chaque mort.

  | Rite | Rôle (garde-fous D08) | Contenu | Principe |
  |---|---|---|---|
  | **Rite de la Moisson** | duel / combat personnel | *Moisson*, drain de vie, *Sacrifice* sur soi | la mort nourrit le Seigneur |
  | **Rite du Charnier** | commandement | cadavres plus durables, Nécromanciens, Squelettes, *Sacrifice* explosif ; *Relève impie* hors prototype | la mort grossit l'armée |
  | **Rite de l'Effroi** | stratégique | *Aura de terreur*, Spectres (vision, marquage, harcèlement des travailleurs) | la mort répand la peur, qui précède l'armée |

  - **Rite de la Moisson *(D113)* : « Le Festin du duel ».**
    - Sceau ***Faim insatiable*** : les cumuls de *Moisson* durent plus longtemps et leur plafond monte (~+2). Garde la famille utile hors duel.
    - Talent clé ***Festin*** : en entrant en duel, le Seigneur **conserve ses cumuls de *Moisson***, convertis en puissance de duel (dégâts et drain) ; chaque coup porté en duel en ajoute un. La bataille se paie en duel : miroir d'*Ordalie* (Aube), qui porte le duel dans la bataille.
    - Lecture pour l'adversaire : un Seigneur chargé de cumuls se voit. Refuser (*Hésitation*) ou affronter un monstre ; le défier tôt, avant le carnage, devient une stratégie.
    - ⚠️ Vigilance : face à un Seigneur chargé, le refus devient la réponse évidente (sain au regard du § 10.6) ; le talent ne doit pas pour autant devenir faible. Plafond des cumuls et conversion à régler en test.
  - **Rite du Charnier *(D114)* : « La Légion d'os ».**
    - Sceau ***Os durcis*** : les Squelettes ont ~+20 % de PV ; les Nécromanciens lèvent plus vite.
    - Talent clé ***Légion d'os*** : dans l'aura du Seigneur, chaque Squelette gagne de l'attaque et de l'armure **selon le nombre de Squelettes proches** (cumuls plafonnés). Une horde faible devient un mur d'os tant qu'elle reste groupée autour de son maître : multiplicateur de commandement. Respecte les rôles de D86 (le Seigneur renforce, le Nécromancien lève).
    - Contre-jeu : dégâts de zone (comme pour *Mur de boucliers*), disperser la horde, l'attirer hors de l'aura. Valeurs à régler en test.
  - Le sceau adverse visible (D103) annonce ce que les Légions vont faire des morts.
  - **Rite de l'Effroi *(D115)* : « Terre maudite ».** Les batailles marquent la carte.
    - Sceau ***Sol profané*** : là où beaucoup sont morts (seuil de morts dans une zone), le sol devient **maudit** ~90 s ; les **unités militaires** ennemies y subissent un léger malus de moral (catégorie D74). Les travailleurs ne sont jamais touchés.
    - Talent clé ***Champ des lamentations*** : sur une terre maudite, l'*Aura de terreur* double de rayon et les morts-vivants des Légions régénèrent leurs PV. Les Légions se battent « chez elles » sur les ruines des batailles passées.
    - Effet stratégique : la carte garde la mémoire des combats ; l'adversaire évite ces zones ou doit les reprendre.
    - Contre-jeu *(révisé par D125)* : le sol maudit **ne se purifie pas** ; le Moine Lumineux atténue le malus sur les unités, *Lumière sacrée* en protège ses unités ~5 s (D404, à valider en test) ; sinon, combattre ailleurs ou attendre la fin (~90 s).
    - ⚠️ Vigilance : nombre de zones maudites plafonné (performance, lisibilité). Une bataille au pied des murs de l'Aube maudit son propre terrain : tension voulue, à surveiller. Valeurs à régler en test.
  - **Rite de l'Effroi — pistes écartées** (choix de l'utilisateur, 2026-10-08) : vision forte (cadavres qui voient), panique des travailleurs ou des villages (jugée ultra frustrante), *Aura de terreur* portée par un Spectre, saut du Seigneur vers un cadavre.
  - ⚠️ Vigilance : au prototype, l'Effroi n'a ni l'*Ossuaire* (palier 3) ni la corruption de zone ; son contenu repose sur l'*Aura de terreur* et les Spectres, **qui entrent au prototype *(D394)*** pour que *Lames spectrales* ne soit pas un talent mort (D194).
  - **Talents des rangées 2 à 6 (prototype)** : méthode D110. **Grille validée *(D116)*** (valeurs indicatives, à régler en test) :

    | Rangée | Moisson | Charnier | Effroi |
    |---|---|---|---|
    | 2 | ***Lame avide*** : hors duel, le Seigneur se soigne de ~10 % des dégâts qu'il inflige | ***Charnier fertile*** : les cadavres restent ~30 % plus longtemps au sol | ***Voix sépulcrale*** : rayon de l'*Aura de terreur* +20 % |
    | 3 | ***Carapace de chair*** : chaque cumul de *Moisson* donne aussi un peu d'armure | ***Maîtres des tombes*** : Nécromanciens +20 % PV, levée à plus grande distance | ***Lames spectrales*** : les Spectres Assassins infligent plus de dégâts aux ennemis sous un effet de moral négatif |
    | 4 | ***Sacrifice vorace*** : *Sacrifice* sur une unité alliée donne en plus 3 cumuls de *Moisson* | ***Éclats d'os*** : l'explosion de *Sacrifice* fait surgir 2 Squelettes **temporaires** (~20 s, serviteurs du Seigneur, D86) | ***Sacrifice maudit*** : l'explosion de *Sacrifice* maudit le sol dans un petit rayon (terre maudite sans seuil de morts) |
    | 5 | ***Exécuteur*** : plus de dégâts contre les ennemis sous 30 % de PV ; chaque achèvement donne 2 cumuls | ***Levée prompte*** : dans l'aura, les Nécromanciens lèvent sans temps de canalisation | ***Effroi tenace*** : les malus de l'*Aura de terreur* persistent ~5 s après la sortie de l'aura |
    | 6 | ***Curée*** : en duel, sous 50 % de PV adverse, le drain de vie du Seigneur double | ***Commandant des morts*** : dans l'aura, l'explosion de *Sacrifice* ne consomme plus le cadavre | ***Hurlement funèbre*** : quand le Seigneur tue une unité, les ennemis militaires proches subissent un bref malus d'attaque (~5 s, cumul plafonné D74) |

    ⚠️ Vigilances : *Éclats d'os* puis *Relève impie* (hors prototype) multiplient les serviteurs temporaires (plafond commun) ; *Sacrifice maudit* + *Champ des lamentations* forment une synergie forte ; *Commandant des morts* fait de chaque cadavre une bombe puis un Squelette.

    **Rangées 7 à 9 *(D196)*** (règles D194 ; valeurs indicatives, à régler en test) :

    | Rangée | Moisson | Charnier | Effroi |
    |---|---|---|---|
    | 7 | ***Moisson des relevés*** (*Relève impie*) : chaque unité relevée donne 1 cumul de *Moisson* | ***Relève nombreuse*** (*Relève impie*) : plafond de serviteurs relevés +2 | ***Relevés effrayants*** (*Relève impie*) : les unités relevées portent une petite aura de malus de moral (rayon court, sans cumul avec l'*Aura de terreur*) |
    | 8 | ***Frappe insatiable*** (duel, *Frappe dévorante*) : drain ~50 % → ~65 % | ***Linceul*** (*Sacrifice*) : une unité alliée sacrifiée laisse un cadavre | ***Marque funeste*** (marquage des Spectres Assassins) : une cible marquée qui meurt maudit le sol autour d'elle |
    | 9 | ***Grand festin*** (*Sacrifice*) : soin du Seigneur +50 % | ***Ossuaire profond*** (*Ossuaire*) : capacité de la jauge +30 % | ***Bile maudite*** (*Cracheur de bile*) : la flaque d'acide maudit le sol pendant sa durée |

    ⚠️ Vigilances : *Relève nombreuse* et le plafond commun des serviteurs temporaires (performance, D190) ; *Linceul* + *Commandant des morts* (recyclage très fort) ; *Marque funeste* et *Bile maudite* dans le plafond des terres maudites (D115), travailleurs jamais touchés.

## Décisions

**D681** (LQ-4, LQ-5 et LQ-12, § 13.3 et § 9, précise D13, D42 et D122, réponses de l'utilisateur du 2026-11-04) : **le Seigneur Damné vient en deux temps.** (1) **Maintenant** : sa **fiche de données** (LQ-12) aux **mêmes chiffres que le Paladin-Commandant** (450 PV, attaque 30, cadence 1,25 s, vitesse et armures du Paladin), réglée à l'essai, **sans kit** ; (2) **plus tard, après la clôture du chantier global du héros** (J8) : *Aura de terreur*, *Moisson*, *Sacrifice*, kit de duel « Le Boucher » (D122) et son arbre de talents. **Ordre du chantier** (LQ-4) : socle multi-faction, puis Aube contre Légions jouable (Zombie, socle en reskin, Guerrier Damné, héros sans kit), puis cadavres, Nécromancien et Squelette. Écartés : le cœur de la faction d'abord, un héros provisoire de l'Aube sans fiche propre.

## Avancement
- GALADRIEL-2006 (galadriel-libre-1915, tip 3b22d209f) : quick_check -Parts tests 3003/3003 PASS (20:30) : Art.Visual.MigrationKeepsEveryType et Sites.HolyColumn corriges, role Legions_Hero = DamnedLord complet ; reste : test mort / retour / XP sur un DamnedLord, capacites du Paladin, puis fusion dans main (rien fusionne)
- 2026-12-18 20:0x GALADRIEL-1940 (galadriel-libre-1915) : voir le Journal, lignes GALADRIEL-1940 et GALADRIEL-2006

## Tâches

- [ ] {prio:60 wt:libre} (C++ (lot groupé : rôle Legions_Hero, nom affiché, hero spawn), Légions, D681, L8a ; reste après GALADRIEL-1550) Seigneur Damné, fiche du héros sans kit (L8a), partie C++. Fait par GALADRIEL-1550 (branche galadriel-libre-1915, 7387631f0 test + 0cbf04b4c correctif) : ligne DamnedLord de UnitTypes.csv (chiffres de Hero, colonne Legions) et lecture du héros par rôle dans HOLAIBrain.as (HOLAIHero.as). Reste : passer Legions_Hero à DamnedLord dans Factions.csv ET dans la copie intégrée HOLFactionRules.cpp:28 (même lot, le test Match.Factions.Tables garde les deux égaux), régénérer UnitTypes.uasset (regen_tables.ps1), noms fr / en / ja (HOLGameNames.cpp, Game.po), test de rôle (FindRoleType(Legions, Hero) == DamnedLord ; un siège démarre avec DamnedLord ; mort, retour et XP ; ni capacité ni talent ni kit de duel), vérifier que les capacités du Paladin ne suivent pas le type, ligne du héros des Légions de Placeholders.txt. Kit et talents restent hors tâche (D681 (2)).
- [ ] {prio:3 wt:Galadriel} (script, tests, Legions, D681, L8a ; CLOTURE-1625) tester GALADRIEL-1550 : la branche galadriel-libre-1915 (7387631f0 test, 0cbf04b4c correctif, HOLAIHero.as / HOLAIBrain.as lisent le role du heros) n a JAMAIS ete compilee ni lancee (aucun rouge vu) ; au premier build : quick_check -Parts tests, attendre 4 rouges sur Script/AI/HOLAIHero_Test.as au checkout de 7387631f0 puis vert apres 0cbf04b4c ; 0 erreur Angelscript ; puis fusionner dans main (le lot C++ Legions_Hero = DamnedLord vient apres)

## Journal

Détail daté, le plus récent en dernier.

- 2026-12-01, vérification d'un écart entre les textes et le jeu (E07, D681) : BUG À LA LECTURE (rien joué), tâche de priorité 60. D681 (1) demande maintenant une fiche propre au Seigneur Damné, avec les chiffres du Paladin mais sans kit, et écarte le héros provisoire de l'Aube ; le plan L8a du journal archivé nomme ce type DamnedLord et en fait le héros des Légions. Le jeu garde Legions_Hero = Hero (Factions.csv:7, copie intégrée HOLFactionRules.cpp:28), dont le nom est « Paladin-Commandant » (HOLGameNames.cpp:104). DamnedLord n'a été trouvé ni dans Script, ni dans Source, ni dans les CSV de Tools/Data ; aucune décision trouvée n'abandonne la fiche et aucune tâche ouverte ne la demande. Non vérifié : les branches non fusionnées, les .uasset et une partie lancée.
- 2026-12-09 14:3x GALADRIEL-1423 (legions-int-2206, aucun commit, rien essaye) : ligne prio:60 Seigneur Damne (L8a) relue : TACHE C++ (regle 3f) : Factions.csv Legions_Hero est recopie en dur dans Source/HeroesOfLiberty/Match/HOLFactionRules.cpp:28 (test HeroesOfLiberty.Match.Factions.Tables garde les deux egaux) ; le seul script a changer (HOLAIBrain.as:767 et 786, Type == n"Hero") n a pas encore de lecture par role ni de type DamnedLord : a grouper dans le lot C++ (UnitTypes.csv DamnedLord + Factions.csv + copie integree + noms fr/en/ja + Placeholders.txt) ; les lignes prio:60 Autel de sang (GALADRIEL-1304 / 1351) et Tour des necromanciens (GALADRIEL-1229) etaient deja faites.
- 2026-12-18 15:5x GALADRIEL-1550 (galadriel-libre-1915, 7387631f0 test puis 0cbf04b4c correctif ; aucun build, TEST_ROUGE: non vu) : chaîne d appel (règle 3f) : le type du héros d un siège vient de HOLStartRules::GetHeroTypeName = HOLFactionRules::GetRoleTypeName(Config, Slot, Roles::Hero), donc du rôle Hero de Factions.csv et de sa copie intégrée HOLFactionRules.cpp:28 : le passage de Legions_Hero à DamnedLord est du C++ (non fait ici : changer Factions.csv seul rendrait rouge Match.Factions.Tables). Fait côté données + script : UnitTypes.csv ligne DamnedLord (Seigneur damné, cellules de Hero sauf Faction = Legions) ; HOLAIHero.as (HeroTypesFrom, HeroTypes, IsHeroType, FindEnemyHeroIndex : type de héros = type du rôle Hero de chaque faction) et HOLAIBrain.as (trois comparaisons à nHero : duel du tutoriel, réponse au duel, proposition de duel) ; HOLAIHero_Test.as (4 tests : héros ennemi retrouvé par rôle, IsHeroType, table intégrée, ligne DamnedLord = ligne Hero). UnitTypes.uasset non régénéré (éditeur) : ReadAIUnitFigures(DamnedLord) ne verra la ligne qu après regen_tables.ps1.
- 2026-12-18 20:3x GALADRIEL-2006 (galadriel-libre-1915, 4bcc53cda 5f5861a99 3b22d209f ; build PASS 20:24, 49 s) : Sites.HolyColumn rouge parce que le test posait le type Hero pour la Legions : le heros vient du role Hero de la table, donc DamnedLord (le test lit maintenant FindRoleType). Art.Visual.MigrationKeepsEveryType : DA_Art_DamnedLord (Mesh = Cylinder du moteur, make_art_visuals.py puis make_art_placeholder_meshes.py, editeur masque, DamnedLord ajoute a UNITS) + ligne ArtVisuals.csv + bloc gele dans HOLArtMigrationFrozen.inl ; le heros des Legions n a donc plus le mannequin du Paladin (Placeholders.txt ligne 44 mise a jour). quick_check -Parts tests 20:30 : 3003/3003 PASS. Chaine lue (pas de test) : mort (HOLHeroSubsystem.cpp:173), naissance au retour (HeroesOfLibertyGameModeBase.cpp:1021) et sites (HOLSiteSubsystem.cpp:286) passent par le role Hero ; l identite de heros d une unite vient de la categorie d armure Hero (UnitTypes.csv, DamnedLord la porte). Reste : un test C++ mort / retour / XP avec un siege des Legions (FWorld de HOLHeroReturnTests.cpp ne place que le type Hero du siege 0), capacites du Paladin, fusion.
- 2026-12-18 22:0x GALADRIEL-2140 (galadriel-heros-2140, 34b9442b1 depuis 3b22d209f ; sans C++) : Script/Tests/HOLDamnedLordHero_Test.as, 3 tests sur les vraies tables (siege 1 -> role Hero -> DamnedLord -> categorie Hero de UnitTypes.uasset, ni King ni Profane ; meme categories / PV que le Paladin ; retour et XP ne prennent qu un niveau). quick_check -Parts tests 3006/3006 PASS (22:06, 596 s dont 367 s en file d editeur) : AUCUN rouge (comportement deja juste, test de garde) ; les 4 rouges HOLAIHero_Test ne sont pas rejoues au checkout de 7387631f0 (DLL). Reste C++ : mort / retour / XP d un siege Legions en monde (HOLHeroReturnTests.cpp ne place que Hero du siege 0), capacites du Paladin, fusion de galadriel-libre-1915.
