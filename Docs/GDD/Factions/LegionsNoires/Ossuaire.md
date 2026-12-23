# 13.3 Ossuaire *(D60, D65)*

[GDD](../../../../GDD.md) > [Légions Noires](../LegionsNoires.md) > Ossuaire

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI seulement ; les autres documents n'ont qu'un lien.

## Règle

  - ***Ossuaire*** *(D60, D65)* : bâtiment économique propre aux Légions, au palier 3. Il transforme les morts des batailles en **réduction du coût de production**. Plus les combats durent, plus les Légions produisent à bas prix (identité d'attrition).
    - **Collecte globale *(D65)* :** chaque mort sur la carte, alliée ou ennemie, remplit une **jauge plafonnée**. Le cadavre **reste sur le terrain** : aucune concurrence avec *Sacrifice*, le Nécromancien et *Relève impie*.
    - **Pas de rétroactivité :** une mort survenue sans Ossuaire construit, ou quand la jauge est pleine, n'est pas comptée. Chaque Ossuaire a sa propre capacité ; en construire plusieurs augmente le plafond total.
    - **Dépense automatique :** au clic de recrutement, la réduction s'applique d'elle-même, puisée dans la jauge. Aucune action du joueur.
    - ⚠️ Vigilance : l'Ossuaire ne répond pas directement aux armures lourdes ; en fin de partie, les Légions comptent sur l'Arbalétrier du socle et le *Cracheur de bile*.

## Avancement
- FARAMIR-0935 (2026-12-23 09:4x, faramir-v6-0935 7d8fa94fc, sans C++) : section « Valeurs actuelles (lues dans le code) » ecrite dans la branche : l Ossuaire n existe pas en partie (aucune ligne de donnees, aucune regle) ; briques voisines lues (journal des morts, jauge generique HOLFactionResourceRules, crochet ScriptUnitCost qui ne traite que le Guerrier damne) ; reste : valeurs a fixer (capacite, reduction, unites, cumul), lot C++ du branchement ; a integrer

## Tâches
- [ ] {prio:342 wt:libre} (C++, Legions, D60 / D65, FARAMIR-0935 2026-12-23) Lot C++ de l Ossuaire, APRES decision des valeurs (capacite, mort par point, reduction, unites visees, cumul avec la Fosse et D66) : ligne de donnees du batiment palier 3 + nom affiche, jauge par proprietaire alimentee par le journal des morts (sans consommer les cadavres), depense a l effet de bord du recrutement (ScriptUnitCost ne rend qu un montant), replication et HUD de la jauge.

## Journal

Détail daté, le plus récent en dernier.
- 2026-12-23 09:4x FARAMIR-0935 (faramir-v6-0935 7d8fa94fc, docs, sans C++, rouge sans objet) : chapitre non commence choisi = Ossuaire.md (domaine pris dans Domaines_pris.md 09:37 ; lignes sans C++ de l enonce ecartees : prio:310 = essai a l utilisateur, prio:60 Fords = regeneration editeur + Map.Table C++, prio:96 / 268 = Auto_Journey.md reserve a la principale). Constat : aucune ligne Ossuaire dans Script / Source / Tools/Data / Localization ; chaine lue : HOLCursedCemeteryRules.as:54 (journal des morts), HOLFactionResourceRules.as (jauge), HOLSpecializationBoardScript.as:87-108 (ScriptUnitCost), HOLLegionsValues.as:19, FactionOverrides.csv (D66 environ -25 %). Reste : A valider (5 points), lot C++ prio:342.
