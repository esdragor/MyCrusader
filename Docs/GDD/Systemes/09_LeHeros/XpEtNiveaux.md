# 9.4 XP et niveaux *(D05, D06, D388, D543, D544)*

[GDD](../../../../GDD.md) > [Le héros](../09_LeHeros.md) > XP et niveaux

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

## Règle

| Source | Exemples |
|---|---|
| **Combat** | ennemis vaincus *(D543 : pas d'XP aux dégâts infligés)*, héros adverses, monstres puissants |
| **Commandement** | présence dans des combats, participation à une victoire, maintien d'une armée sous commandement, objectifs tactiques |
| **Exploration** | découverte de zones, de lieux importants, d'événements |
| **Développement** | construction de structures majeures, amélioration de la civilisation, recherche de technologies |
| **Territoire** | contrôle de points stratégiques, prise d'objectifs, expansion |
| **Événements** | participation à certains événements mondiaux, objectifs spécifiques |

Le but est d'éviter que « tuer le plus d'unités » soit la seule voie de progression.

**XP de territoire *(décision D388)* : l'expansion et des relais neutres.** Comptent pour l'XP de territoire, au prototype : les **centres secondaires** (D384) et des **relais** (nom provisoire), lieux **neutres posés par la carte** (placement symétrique, nombre : level design), façon bâtiments capturables de BFME. Un relais se **prend en s'y tenant sans ennemi** (règle de la ruine, D348, et de l'autel, D380) et reste à son preneur jusqu'à ce qu'un ennemi le reprenne. Il donne **de l'XP par minute** au héros, **rien d'autre** (pas de vision : pas d'effet trop fort). Part de chaque source dans les ~15 % à régler en test.

**Répartition *(décision D05, infléchie par D543)* : un socle de développement, un bonus militaire.**

| Famille | Part indicative de l'XP d'une partie |
|---|---|
| Développement | ~ 35 % |
| Territoire | ~ 15 % |
| Combat + Commandement | ~ 35 % |
| Exploration + Événements | ~ 15 % |

- Un joueur qui se développe sans se battre atteint ses paliers **un peu plus tard** que les moments indicatifs (§ 9.5) *(D543)*. Celui qui domine militairement les atteint **plus tôt**, sans pouvoir s'envoler.
- **Commander une armée en combat rapporte de l'XP** : les unités qui combattent dans le rayon de commandement en font gagner au héros. Cela encourage le héros à se placer au front (§ 9.2).
- **Rattrapage :** tuer un héros de niveau supérieur rapporte beaucoup d'XP ; tuer un héros de niveau inférieur en rapporte peu.
- Les pourcentages sont des cibles d'équilibrage, à mesurer en test sur des parties de référence (humaines et IA).

**XP pendant la récupération *(décision D06)* :** les sources liées à la civilisation (développement, territoire, exploration par les unités, événements) continuent de rapporter de l'XP. Seuls le combat et le commandement s'arrêtent. Le héros peut monter de niveau et ouvrir un palier pendant sa mort.

⚠️ Courbe d'XP par niveau : seuils indicatifs des niveaux 2 à 6 donnés par D543, à régler en test ; niveaux suivants à définir en test **[Q04]**.

## Décisions

**D809** (XP d'exploration, § 9.4, D05, D06, 2026-11-15, réponse à `Q-exploration-xp`) : **Q1 C** : l'exploration paie **par tranche** (3 XP, carré de 16 x 16 cases à sa 1re case explorée) **et par lieu** (25 XP à sa 1re vue) : préréglage `HOLExplorationXP::Preset(0)`, défaut codé. **Q2 B** : le lieu ne paie à la 1re vue que s'il n'a **pas d'autre paiement** (l'autel du Volcan, les futurs lieux) ; relais (XP de territoire à la minute, D388) et camps neutres (récompense de nettoyage) ne sont **pas payés deux fois**. Dans un camp à plusieurs sièges, chaque siège est payé (défaut codé) ; le partage entre alliés reste à décider. Journal : `ExplorationXPInProgress.md`.

**D543** (Héros — Courbe d'XP et quantités, 2026-10-29, § 9.5, § 9.4) : **L'XP vaut le coût, pondérée par source** (J8b-Q2, A de la recommandation **amendée par l'utilisateur** : « à quantité équivalente, l'explo donne moins que l'économie qui donne moins que le militaire » ; valeurs indicatives, à régler en test, [Q04]). **Base** : le **coût en ressources** de ce qui est tué ou bâti (Paysan 50, Lancier et Archer 80, Homme d'armes 120 ; Maison 50, camps 100, Caserne 150) × le **poids de la source** : **combat ×1** (unité tuée par le héros) ; **commandement ×0,75** (ennemi tué par ses troupes à 3 cases, 12 m, ou moins du héros vivant) ; **développement ×0,5** (bâtiment achevé) ; plus tard **exploration et territoire ×0,25**. XP arrondie vers le bas (Paysan tué par les troupes : 37 ; Maison : 25). **Héros ennemi tué** : 300 × (niveau de l'ennemi / niveau du tueur) × le poids de la source (×1 s'il est tué par le héros, ×0,75 par ses troupes près de lui ; rattrapage, D05). **Seuils cumulés** : niveau 2 = 200, 3 = 600, 4 = 1 300, 5 = 2 200, 6 = 3 300. Lecture : développement seul ≈ 450 XP à 7 min (≈ 900 de bâtiments), niveau 3 vers 9-10 min ; un joueur qui se bat y arrive vers 6-7 min. **Infléchit D05** (développement ~35 % = combat + commandement ~35 %, paliers « à l'heure » en se développant) : le militaire pèse plus, le joueur pacifique ouvre ses paliers un peu plus tard. Écartés : **points fixes par événement** (un Paysan vaut un Homme d'armes), **XP aux dégâts infligés** (XP par petits bouts à chaque coup ; le commandement couvre le cas des troupes qui achèvent).

> Note de lecture (découpage des docs, D543) : « Plus tard exploration et territoire ×0,25 » : les montants sont fixés depuis par D809 (3 XP par tranche, 25 XP par lieu) et D587 (10 XP par minute pour un relais ou un centre secondaire tenu).

**D544** (Héros — Statistiques par niveau, 2026-10-29, § 9.4) : **+8 % de PV et d'attaque par niveau** (choix de l'utilisateur, conforme à la recommandation ; J8b-Q3 ; indicatif, à régler en test). Linéaire sur la base du niveau 1 : niveau N = base × (1 + 0,08 × (N − 1)) ; **niveau 6 : 630 PV, attaque 42** (tient tête à ~7-8 unités, proche de D17 ; les troupes progresseront avec les paliers). Dégâts aux bâtiments inchangés ; vitesse, portée, cadence et armures fixes. Au passage de niveau, les **PV gagnés s'ajoutent aussi aux PV actuels** (un héros qui revient est à pleins PV de son niveau ; au niveau 2 : 486 PV, attaque 32,4). Écartés : **PV seuls +10 %** (montée peu sensible), **+15 %** (boule de neige, loin de D17).

**D587** (Relais — XP par minute, 2026-11-01, § 9.4) : **RQ1 = A** (réponse de l'utilisateur, conforme à la recommandation) : un relais tenu et un centre secondaire tenu donnent chacun **10 XP par minute** au héros du propriétaire (constantes de `Script/Relays/HOLRelayRules.as`, déjà codées) ; tenir trois relais quinze minutes vaut 450 XP (le niveau 2 passé, le 3 en vue) : le territoire compte sans remplacer le combat ni le développement (~15 % de l'XP d'une partie de 30 minutes, D388). Valeur de départ, à régler en test. Écartés : B, 20 XP par minute (une course aux relais dès le début, le joueur qui les tient « s'envole », contraire à D05) ; C, 5 XP par minute (les relais ne changent presque rien au niveau du héros). Précise D388. Journal : `RelaysInProgress.md`.

**D1019** (En équipe, qui reçoit l'XP d'exploration, précise D809 ; 2026-12-01, `Q-ecarts-docs-1201` question 29, option A) : réponse de l'utilisateur, citation : « ok, pousse et comme recommandé ». **A** : chaque allié reçoit toute l'XP, comme aujourd'hui ; un seul éclaireur profite à tous, et une grande équipe gagne plus d'XP au total. Recommandation suivie : A, parce qu'éclairer reste utile à toute l'équipe sans concurrence entre alliés ; à revoir si les héros montent trop vite en équipe.

## Avancement
- XP d'exploration (D809) : FAIT sur voies-cpp-1455 (SAURON-1055, test b06eb77e rouge, correctif c8bcfa1e, tests 2682/2683) et VU EN MATCH REEL (SAURON-1121, scenario hero_altar_xp fc15eb53, carte Fords : +25 une seule fois, aller-retour sans gain) : les autels du Volcan paient 25 XP une fois ; en attente de fusion dans main

## Tâches

- [x] {prio:259 wt:Sauron} (C++, D809 Q-exploration-xp) XP d'exploration : tranches deja dans main ; LIEUX faits par SAURON-1055 sur voies-cpp-1455 (HOLVisionSubsystem::ListExplorationPlaces, case de chaque autel du Volcan, test HeroesOfLiberty.ExplorationXP.AltarPaysOnce rouge b06eb77e puis vert c8bcfa1e, after_commit PASS 2682/2683, seul rouge connu Test_LegionsNecropolisGrid) ; reste la fusion dans main

## Journal

Détail daté, le plus récent en dernier.

- 2026-12-01, vérification d'un écart entre les textes et le jeu (E32, D809) : QUESTION POSÉE. D809 laisse ce partage « à décider », et la fiche Q-exploration-xp (Docs/Archive/Retours_2026-11-15) le note comme un défaut codé hors des deux questions auxquelles l'utilisateur a répondu ; aucune réponse plus récente trouvée. Dans le code, chaque tranche ne paie qu'une fois par camp, puis chaque siège du camp reçoit la totalité de cette XP (HOLVisionSubsystem.cpp:406-445, AddXP l. 443) : à 4 alliés, une tranche de 3 XP donne 3 XP à chacun des 4 héros, quel que soit l'éclaireur. Lu dans le code, pas d'essai en équipe.
- 2026-12-03, SAURON-1036 (worktree Sauron, voies-cpp-1455 fusionne avec main b455f9d5) : prio:259 est FAIT EN PARTIE dans main. Chaine d'appel : HOLVisionSubsystem::PayExplorationXP (HOLVisionSubsystem.cpp:406-445) -> HOLExplorationXP::OnCellExplored (HOLExplorationXPRules.cpp) -> Heroes->AddXP(Exploration) : tranches payees (3 XP, preset C, defaut), relais (HOLRelaySubsystem.cpp:265) et camps (HOLCampSubsystem.cpp:286) a part. Les lieux (25 XP a la 1re vue) ne paient rien : les trois appels recoivent une liste de lieux vide et NewState(..., 0). Aucune liaison script ne donne les cases de la brume ni les autels du Volcan (HOLVolcanoLayout AltarLocation), donc le correctif est du C++ (premier .cpp : HOLVisionSubsystem.cpp), non compile dans l'agent : a mettre dans le lot C++ de la seance. Aucun code ecrit, aucun commit.
- 2026-12-03 11:20, SAURON-1055 (worktree Sauron, voies-cpp-1455) : prio:259 LIEUX faits. Test C++ AltarPaysOnce (b06eb77e) rouge vu a 11:12 (2681/2683), correctif c8bcfa1e : HOLVisionSubsystem.cpp ListExplorationPlaces au 1er update lit UHOLVolcanoSubsystem::GetSites (Altar.bPresent/Location -> case de brume), dimensionne PlaceDone de chaque camp, passe la liste a MarkExploredAtStart/OnCellExplored ; after_commit PASS build 203 s, tests 2682/2683. Reste : fusion de voies-cpp-1455 dans main ; autels explores dans la 1re seconde ne paient rien (voulu).
- 2026-12-03 11:4x, SAURON-1121 (worktree Sauron, voies-cpp-1455, sans C++) : XP des lieux VUE EN MATCH REEL. Chaine d'appel : PayExplorationXP -> ListExplorationPlaces -> UHOLVolcanoSubsystem::GetSites (HOLVolcanoSubsystem.cpp LoadLayout, layout de la carte charge a OnWorldBeginPlay, avant le 1er update) ; le site est bien pose par la carte Fords (log '1 volcano site(s) placed by the map', autel (0, 0)). Piege vu : le json de scenario par defaut a un brouillard DESACTIVE (Fog mode Disabled : aucun XP d'exploration, HOLVisionSubsystem.cpp:376) ; le menu donne Normal (HOLNewGameReadLibrary.h:118) : le scenario met fogMode Normal. Scenario Tools/Scenarios/hero_altar_xp (fc15eb53) : le heros part de (-17535, 300), va a l'autel, revient, y retourne ; log Saved_Tests\Logs\scenario_hero_altar_xp.log : 'Hero XP: slot 0 +25 (exploration), xp 31' UNE SEULE FOIS (les autres lignes +3 = tranches, xp 37 final ; aucun gain au retour ni au 2e passage). PNG altar_xp_arrive vu (autel du pont, barre d'XP 37/200). Preflight : tout OK sauf 'fichiers non commites' (corrige par le commit). GESTE interne (hol.Select.OrderNear), SON non entendu : LOGIQUE SEULEMENT, pas de Retours\E-*.md. Rien a corriger, pas de C++. Reste : fusion de voies-cpp-1455 dans main.
