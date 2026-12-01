# 16.6 Armée et combat *(D411, D451 à D469)*

[GDD](../../../../GDD.md) > [Orientation technique](../16_OrientationTechnique.md) > Armée et combat

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

## Règle

**Parcours J7 : l'armée et le combat *(D327, D328, D451 à D469, fait le 2026-10-25)*** — à la fin de J7, le joueur bâtit une **Caserne** (case R de la grille du Paysan), y produit des **Lanciers**, des **Hommes d'armes** et des **Archers**, les range en **groupes de contrôle**, les déplace **en rangs** et les envoie se battre ; les contres se voient, les morts tombent et restent au sol *(D451, D452)*. J7 est coupée en trois parties jouables, **J7a** l'armée, **J7b** la mêlée, **J7c** le tir, chacune close par un essai de l'utilisateur *(D451, D456)*. **Armée** : Maj + chiffre crée ou agrandit un groupe, Ctrl + Maj + chiffre retire, deux appuis centrent, Ctrl + A toute l'armée ; un ordre au sol fait marcher le groupe **en files** à plein pas puis le range **en rangs** à l'arrivée (carré impair pour un type, lignes par priorité pour plusieurs, vraies lignes pour les Paysans), orienté et élargi par le glisser du clic droit ; retardataires et petits blocs rejoignent ; plus de formation dès qu'on engage *(D453, D464)* ; **le bloc marche à la vitesse de son membre le plus lent** (une unité plus rapide rattrape le groupe puis se colle à sa vitesse ; décidé le 2026-11-01, *D617*, qui amende le « plein pas » de D464). **Mêlée** : processeur maison au serveur, dégâts façon AoE4 (attaque + bonus − armure), portée par arme, riposte, attaque, attaque-déplacement, arrêt, maintien de position sans riposte face à une allonge plus longue *(D454)* ; l'**ennemi fait mur** et le front tient (zone de contrôle, garde côté ennemi) *(D465)*. **Tir** : la flèche touche toujours, vol selon la distance, pas de portée minimale, cible la plus proche ; flèches déduites et dessinées chez le client, lâchées au quart du geste *(D457 à D462)*. **Réseau** : activité sur 4 bits, PV exacts d'une unité blessée, cible pendant l'attaque (57 bits pour une unité intacte qui ne se bat pas) ; barres de vie dans la sélection et sur les blessés ; corps gardé 30 s par chaque client *(D455, D463)* ; files d'ordres envoyées au seul propriétaire, dessinées en lignes de couleur *(D328)*. **Vérification** : `quick_check` en deux niveaux, rapide par défaut, `-Full` aux clôtures *(D327)* ; simulation reproductible (graine par scénario, empreinte de bataille) *(D468)*. **Mesures de fin de J7** (J7c.4, au repos, `chapter_measures.ps1`), toutes PASS : **S1 1,25 ms**, **S2 2,92 ms**, **S7 2,31 ms**, **S3 5,62 ms** et **S4 5,89 ms** (seuil des batailles de 6 ms, D342 ; S4 en tiers, D466 ; 14 → 5,6 ms par des optimisations identiques, D467), **S5 32,1 à 32,6 Ko/s** par client (seuil relevé à 34 Ko/s, D450 ; écart affiché 24-25 cm), **S5 en combat ~22 Ko/s**, 12-13 cm (vitesse nulle des immobiles, D469). Restent pour plus tard : cavalerie et deuxième attaque à déclencheur (D345), bonus de hauteur (D461), cadavres objets de jeu (D86), variantes de chutes, croisement de foules ennemies (chantier du déplacement). **J7 est close.**

## Décisions

**D411** (Technique — La ligne au combat, 2026-10-23, § 16.6) : **La vague de J7c.4, pas « tenir le rang »** (souhait de l'utilisateur : « dès qu'un élément d'un bloc est au combat, il n'y a plus de bloc et formation qui tienne ») : « tenir le rang » a été **codé et essayé** (11 règles validées : seul le premier rang marche à l'ennemi, les rangs de derrière gardent leur case, frappent à portée, se décalent d'une file au plus, comblent les morts ; `RearFlank` coupé) puis **refusé à l'essai** (`melee_formed` : « c'est pas du tout ça ! ils ne sont pas censés rester en bloc, une ligne / vague devrait se former »). Retenu (A) : au contact, la **vague** validée au 7e essai de J7c.4 (rangs tassés derrière les amis, glissade, débordement par les bouts, ligne qui s'allonge et enroule le flanc) ; code de la ligne tenue retiré (sauvegardé hors du dépôt). Écartés : déploiement en ligne mince au contact ; formation déjà mince à l'ordre (à revoir si la ligne de départ reste trop épaisse).

> Note de lecture (découpage des docs, D411) : Précisée par D577 (le rang glisse pour réunir deux demi-places), D632 et D641 (soldat sans place libre autour de sa cible).

**D465** (Technique — La ligne de front, 2026-10-22, § 16.6) : **L'ennemi est un mur, le front tient** (choix de l'utilisateur, essais `melee_formed`, `melee_front_a`, `crowds_cross`) : **zone de contrôle** (un soldat de mêlée qui passe à moins de ~1,5 m d'un ennemi s'arrête et l'engage) ; **garde côté ennemi** (une paire ennemie qui se chevauche se sépare sans jamais passer du côté ennemi, correction plafonnée par pas) ; au front, **l'ami prend toute la poussée** ; une unité ne compte comme « front » que si elle ou l'ennemi touché combat (`FrontNeedsCombat`) ; un marcheur pousse toujours ses amis. Écartés : un seul rang poussé ; attente derrière un ami qui combat (essayée puis retirée) ; ennemis qui se bousculent en se croisant (« B » : tremblements et blocages).

> Note de lecture (découpage des docs, D465) : Précisée par D577 (l'ami qui frappe, poussé par un soldat qui marche vers un combat, glisse le long de l'ennemi) ; un soldat sans place libre autour de sa cible suit D632 et D641.

## Avancement

- À VÉRIFIER (découpage des docs, rien changé ; D465) : d'après une lecture du code, la zone de contrôle ignore un ennemi déjà entouré, sauf la cible déjà tenue (`hol.Combat.ZoneSkipFull`) ; le suivi du document 07 dit ce correctif validé, mais aucune décision numérotée ne l'écrit.

## Tâches

## Journal

Détail daté, le plus récent en dernier.
