# 14.3 Sites sacrés *(D359, D429 à D431, D697 à D703)*

[GDD](../../../../GDD.md) > [Victoire, modes et momentum](../14_VictoireModesEtMomentum.md) > Sites sacrés

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

## Règle

- ***Sites sacrés*** *(D359, à envisager, après le prototype)* : option façon AoE4, cochable au lancement : des points de la carte à **tenir tous ensemble 10 min** *(D747)* donnent la victoire, **en plus** de la voie du forum. Proche du mode Domination : à distinguer quand on les concevra. **Qui prend un site *(décision D429)*** : l'**unité sainte** de chaque faction, comme le moine d'AoE4 (Moine, Moine Lumineux, Moine élite des Héritiers ; **Nécromancien** pour les Légions, sans soigneur, D210), **et le héros** *(choix de l'utilisateur : « A et B sûrement, à tester »)* ; le site se tient comme la ruine (une unité adverse, sauf un Paysan *(D698)*, dans la zone gèle le compte). ⚠️ À tester : le héros ne doit pas devenir obligatoire pour gagner (pilier « important sans être obligatoire ») ; le duel (D18) ne doit pas servir à geler un site. **Ce que rapporte un site *(décision D430)*** : **de l'or par minute** à celui qui le tient, comme AoE4 (petit revenu : 30 or par minute et par site *(D748)*, à ajuster en test) : une raison de prendre les sites tôt, distincte des relais (XP, D388). **Le compte vers la victoire *(décision D431)*** : tenir **tous** les sites 10 min *(D747)* (en équipe, les sites des coéquipiers comptent ensemble), compte **annoncé à tous** avec le temps restant ; il **se gèle** quand un site est contesté (une unité adverse, sauf un Paysan *(D698)*, dans la zone) et **repart de zéro** quand un site **change de main** : il faut reprendre un site, pas seulement y passer. **Dossier de développement : `SacredSitesInProgress.md` (D697 à D703** : site distinct du relais, prise sans geste par l'unité sainte ou le héros, gel par toute unité sauf Paysans, or au preneur seul, 600 s constants *(D747)*, ni duel ni construction dans la zone, site caché de base, IA par niveau, fin par défaite de tous les adversaires, camp = joueur ou alliés mutuels**).**

## Décisions

**D697** (SQ-1 et SQ-2, § 14.3, précise D359 et D429 à D431, réponses de l'utilisateur du 2026-11-04) : **le site sacré est un objet distinct du relais.** Autre lieu, autre anneau, autre visuel, mais il **réutilise le moteur de prise des relais** (présence par camp, décompte, réplication) ; le relais garde son XP (D388), le site son or et sa victoire. **Nombre et lieux posés par chaque carte, sans formule** (level design) ; seule la symétrie par un tour d'une place est testée. Écartés : des relais qui deviennent sacrés, sites à la place des relais, nombre fixe (milieu + un par place, toujours 3).

> Note de lecture (découpage des docs, D697) : en partie remplacée : D740 et D741 fixent le nombre (2 par carte, 3 au plus) et la symétrie par demi-tour, au lieu du tour d'une place ; le reste est valable.

**D698** (SQ-3, SQ-4 et SQ-11, § 14.3, précise D429 et D348, réponses de l'utilisateur du 2026-11-04) : **prise, gel, propriété.** On **prend** un site en y **entrant** avec une unité sainte ou le héros, **sans geste** (la prise démarre seule) ; **toute unité vivante adverse sauf les Paysans gèle** la prise et le compte (Neutre compris, D401) ; un site pris **reste à son preneur jusqu'à reprise** (comme le relais), sans garde permanente. Écartés : tout geler (même un Paysan), geler par l'unité sainte et le héros seuls, ordre explicite « Consacrer », propriété perdue au départ de l'unité sainte.

**D699** (SQ-5 et SQ-8, § 14.3, précise D430 et D431, réponses de l'utilisateur du 2026-11-04) : **l'or par minute va au preneur seul** (pas à ses alliés) ; **le compte de victoire dure 300 s, constante de jeu à régler en test** (pas de réglage au salon : la case « Sites sacrés » est un simple booléen). Écartés : or partagé dans l'équipe, durée au salon (3, 5 ou 10 min).

> Note de lecture (découpage des docs, D699) : en partie remplacée : D747 passe le compte de 300 s à 600 s ; D748 fixe 30 or par minute ; or au preneur seul et absence de réglage au salon restent valables.

**D700** (SQ-6 et SQ-7, § 14.3, précise D429 et D403, réponses de l'utilisateur du 2026-11-04) : **aucun duel dans la zone d'un site** (un défi y est refusé d'office, comme au forum) et **aucune construction dans la zone** (les tours du bord restent possibles). Écartés : duel permis avec compte figé, duel permis sans chasser les troupes, construction libre, tours permises mais ni murs ni portes.

**D701** (SQ-9 et SQ-15, § 14.3, précise D431 et D445 à D449, réponses de l'utilisateur du 2026-11-04) : **visibilité et annonces.** Un site **n'est pas visible de base** ; il l'est **s'il est pris, en train d'être pris, ou une fois exploré** (le brouillard de guerre s'applique ensuite). **Fil de messages à tous + alerte majeure pour son camp** (prise, perte, début, gel et remise à zéro du compte), sur le modèle de la ruine. Écartés : sites publics dès le départ, fil sans alerte.

**D702** (SQ-10, SQ-14 et SQ-16, § 14.3 et § 14.4, précise D421, D422 et D429, réponses de l'utilisateur du 2026-11-04) : **IA par niveau** comme les relais (Facile ignore les sites ; Normal envoie son unité sainte ou son héros avec un détachement au site neutre le plus proche ; Difficile reprend aussi les siens et vient contester un compte adverse) ; **colonne « unité sainte » par faction** dans la table des factions (Aube : Moine et Moine Lumineux ; Légions : Nécromancien) ; le héros prend toujours ; **Régicide, Catastrophe et Carte explorée se combinent telles quelles, sauf Nomade** (aucun groupe de départ dans la zone d'un site). Écartés : IA identique à tous les niveaux, IA qui ignore les sites, liste fixe de types saints dans le code, Nomade qui démarre dans un site, Nomade exclu.

**D703** (SQ-12 et SQ-13, § 14.3, précise D431 et D373, réponses de l'utilisateur du 2026-11-04) : **fin et camps.** Au terme du compte, **tous les adversaires du camp gagnant sont vaincus d'un coup** (nouvelle raison de défaite « sites sacrés », chemin de l'effondrement D358, bandeau « Victoire sacrée »). Un **camp** = un joueur seul ou l'ensemble de ses alliés mutuels (D369) ; une **rupture d'alliance** en cours de compte change le camp et le **remet à zéro**. Le forum reste une voie de victoire en parallèle. Écartés : arrêt net de la partie, chacun seul même en équipe.

**D822** (Sites sacrés, S7, D699, 2026-11-15, réponse à `Q-sites-grisage`) : **A** : l'écran « Nouvelle partie » sait qu'une carte a des sites sacrés par **le tableau des cartes du code** (`FHOLMapInfo::NumSites`, `HOLMapRules.cpp` ; 2 partout, comme `common.py`) ; une carte à 0 est grisée ; aucune carte n'est grisée aujourd'hui. Le jeu reste sûr grâce à la vérification des sites au chargement. Une valeur par carte à changer le jour où une carte n'a pas de sites. Journal : `SacredSitesInProgress.md`.

**D734** (Sites sacrés, § 13, précise D429 à D431, réponse de l'utilisateur du 2026-11-05 soir) : **un soldat adverse seul sur un site dont un autre camp a commencé le compte le gèle** (option A) ; **un preneur d'un autre camp repart de zéro** (option B), alors qu'un allié du même camp continue le compte. Écartés : sans effet, fait reculer le compte, le compte hérité. Dossier : `SacredSitesInProgress.md`.

**D740** (§ 17, Sites sacrés, réponse du 2026-11-07 à `Q-sites-nombre`) : **2 à 3 sites AU TOTAL par carte, variable selon la carte** (et non un site par place). **D741** (réponse du 2026-11-08 à `Q-sites-symetrie`) : **option A : symétrie par un demi-tour**, 2 sites par carte sur un diamètre (`SITE_COUNT_DEFAULT = 2`, `SITE_COUNTS` par carte), le 3ᵉ site au milieu reste impossible dès 4 places (autel du volcan) ; B (3 sites sans symétrie exacte) possible plus tard. Code : `Tools/Editor/maps/common.py`, `sites_test.py` (branche `maps`).

**D747** (§ 17, Sites sacrés S10, précise D699, réponse du 2026-11-08 à `Q-sites-victoire`) : **option C : il faut tenir TOUS les sites sacrés 600 s (10 min) pour gagner** (et non 300 s) ; le compte gèle quand un adversaire est dans la zone d'un site et repart de zéro quand un site change de main ou qu'une alliance rompt ; le forum reste une voie de victoire en parallèle. Réglage `hol.Site.VictorySeconds` (`HOLSite::DefaultVictorySeconds`, `VictorySeconds` dans `Script\Sites\HOLSiteVictory.as`).

**D748** (§ 17, Sites sacrés S6, précise D699, réponse du 2026-11-08 à `Q-sites-or-par-minute`) : **option A : un site tenu verse 30 or par minute à son propriétaire seul, le même taux pour tous les sites** (deux sites = 60 / min), report des fractions ; réglage `hol.Site.GoldPerMinute` (`HOLSite::DefaultGoldPerMinute`), à ajuster après une partie 1c1 avec un site tenu 10 minutes. Code : S6, branche `net-playtest` (`48b9831`).

**D757** (§ 17, Sites sacrés, précise D740 et D741, réponse du 2026-11-09 à `Q-sites-arbres-zone`) : **option B : les arbres et mines dans la zone d'un site sacré sont retirés des sources** (celles dont le centre est dans le disque de 12 m d'un site, comme `drop_reserved` le fait pour les relais, les camps et l'autel) : zone toujours dégagée, les tirages ne bougent pas. Réglage `SITES_CLEAR_SOURCES = True` dans `Tools\Editor\maps\common.py`, à coder avant la régénération des cartes. Écartées : A (ne rien retirer), C (réserver le disque avant le tirage des bosquets).

> Note de lecture (découpage des docs, D757) : « à coder » est périmé : `SITES_CLEAR_SOURCES = True` est dans `Tools\Editor\maps\common.py` (la régénération des cartes n'a pas été vérifiée) ; la règle reste valable.

**D985** (Sites sacrés avec Nomade, distance minimale de départ, § 14.3, chiffre D702 ; 2026-11-13 ~19:12, réponse à `Q-sites-nomade-distance`, dans la conversation) : **B : « La zone plus la vue d'un Paysan (12 + 32 = 44 m) »** : un groupe de départ Nomade est à 44 m au moins du centre d'un site ; « aucun groupe ne voit un site au départ, la course démarre à égalité pour tous ». Écartés : A (juste hors de la zone, 12 m), C (40 m du centre).

## Avancement

## Tâches

## Journal

Détail daté, le plus récent en dernier.
