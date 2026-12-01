[GDD](../../../GDD.md) > Templiers

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI seulement ; les autres documents n'ont qu'un lien.

> **Sous-documents** : [Citadelles templières](Templiers/Citadelles.md) ; [Frère convers](Templiers/FrereConvers.md) ; [Grand Maître](Templiers/GrandMaitre.md) ; [Pèlerins armés](Templiers/PelerinsArmes.md) ; [Prêcheur de croisade](Templiers/Precheur.md) ; [Reliquaire](Templiers/Reliquaire.md) ; [Sénéchal](Templiers/Senechal.md) ; [Appel à la croisade](Templiers/AppelDeCroisade.md) ; [Commanderies](Templiers/Commanderies.md).

### 13.7 Templiers *(décision D87)*

**Sixième faction, à part entière.** Ordre militaire et religieux, fondé entre autres sur l'**appel à la croisade**.

**Principe *(décision D93)* : une faction « lore accurate », quasiment sans fantasy.** Les Templiers sont l'ordre historique : pas de magie, pas de surnaturel, pas de créatures. Leur foi s'exprime par le **moral** (D74), la **discipline**, l'**organisation** (commanderies, or, frères convers) et des faits d'armes historiques. Dans un monde de dragons, de morts-vivants et de magie, c'est ce réalisme qui les rend reconnaissables (pilier 5). Tout élément de conception templier doit passer ce filtre.

**Distinction avec l'Ordre de l'Aube :** deux factions de chevaliers saints, deux doctrines. L'Aube **tient et protège** (défense, Honneur, remparts) ; les Templiers **partent en croisade** (offensive, guerre sainte). La différence doit se lire au rythme de jeu **et à l'œil** : silhouettes, couleurs et architecture nettement distinctes de l'Aube (⚠️ point de vigilance, pilier 5).

**Point fort (timing) *(décision D130)* : solides en continu, sommet pendant une croisade.** Les Templiers sont une faction offensive **compétitive à tout moment de la partie** (noyau fixe, frères convers, citadelles, commanderies) ; ils n'ont **pas de creux marqué** pendant la recharge de l'appel. Leur **pic de puissance**, c'est la croisade : armée réelle + troupes de croisade + bonus de moral, des croisades de plus en plus fortes au fil des paliers (commanderies, gloire, citadelles).
- Conséquence : le contre-jeu principal porte sur **la croisade elle-même** (défendre la cible, intercepter la colonne, tenir jusqu'à la fin du délai), pas sur une fenêtre de faiblesse après elle.
- ⚠️ Vigilance d'équilibrage : la force « hors croisade » doit rester dans la moyenne des factions, sinon le pic s'ajoute à une base trop haute. La recharge et le contrecoup d'un échec (*Désillusion*) restent les leviers de réglage.

**Mécanique signature : L'APPEL À LA CROISADE *(décision D88)* — une cible, un enjeu.**

- **[Appel à la croisade](Templiers/AppelDeCroisade.md)** : déroulement, armée, taille, murs, or, bouton du Forum.
- **[Commanderies](Templiers/Commanderies.md)** : accès, gloire, voies Fer, Foi et Pierre, unités et contingents, poudre maltaise, lieux de recrutement de toutes les unités propres.

**Économie *(D91)* : les frères convers et l'or de la croisade.**

- **[Frère convers](Templiers/FrereConvers.md)** *(D91)* : l'ouvrier des Templiers.

**Unités propres *(D92)* : un noyau fixe, plus des commanderies.**

| Unité | Disponibilité | Rôle | Traits (provisoires) |
|---|---|---|---|
| ***Chevalier du Temple*** | toujours | cavalerie lourde de choc | charge ; « on ne recule pas » : frappe plus fort quand il est en infériorité numérique autour de lui |
| ***Porte-gonfanon*** | toujours | soutien / étendard | porte le *Beauséant* : effet de moral (D74) pour les Templiers proches tant que l'étendard est levé ; s'il tombe, *Désarroi* (malus bref). Cible prioritaire pour l'adversaire |

- **Les autres unités templières viennent des commanderies (D90) :** chaque commanderie choisie **débloque une unité recrutable** et **ajoute le même type de troupe à la croisade**.
- **Exception assumée** à « 3 emblématiques par faction » : 2 fixes + 3 débloquées par les commanderies (une par palier).
- **Écarté :** archer monté (*Turcopole*), à la demande de l'utilisateur.
- ⚠️ Vigilance : beaucoup d'unités à concevoir (9 + 2), et à distinguer du socle commun et de l'Aube (Sergent du Temple ≠ Homme d'armes, Frère infirmier ≠ Moine Lumineux).

**[Citadelles templières](Templiers/Citadelles.md)** *(D95, D96)* : le bâtiment propre aux Templiers.

**Héros : [le Grand Maître](Templiers/GrandMaitre.md)** *(D94, D97 à D101)* : kit RTS, duel et arbre de talents.

## Décisions

**D1004** (Voie Pierre : les valeurs de D962 s'ajoutent-elles aux effets de D133, précise D962, D133, D141 ; 2026-12-01, `Q-ecarts-docs-1201` question 14, option A) : réponse de l'utilisateur, citation : « ok, pousse et comme recommandé ». **A** : les deux ensemble. Le pavois planté réduit de 30 % les tirs de face, le Frère maçon sape et répare à 2 % par seconde, le Beffroi fait passer les troupes et frappe murs et portes à +50 %. Chaque unité garde son rôle propre ; la voie Pierre est la plus forte en siège. Recommandation suivie : A, parce que D962 se présente comme des valeurs pour les effets de D133 et que D331 a encore besoin de Planter le pavois.

## Avancement

- ELROND-1415 (2026-11-30 14:2x-14:4x, worktree HeroesOfLiberty-Elrond, branche croisade-1400 depuis main f23118d, C++ NON COMPILE) : bouton d'appel de croisade du Forum Templier (D948, D956) code en branche (stub + test rouge d646578 non vu, correctif af186e2) ; champ voie dans le contexte + case V grisee sans voie B (17047c1 rouge non vu, d79ec63) ; Forum + LOCTEXT FieldChapel (d486646, a7daba9) ; RESTE : build principale, quick_check tests, GatherText, noms de Galadriel (CommandGridInProgress.md)

## Tâches

- [ ] {prio:60 wt:libre} (script et C++ à répartir, Templiers, D1004 ; `Q-ecarts-docs-1201` question 14) voie Pierre : effets de D133 ET valeurs de D962 (pavois planté -30 % de face, Frère maçon qui sape et répare à 2 %/s, Beffroi qui fait passer les troupes et frappe murs et portes à +50 %) ; à coordonner avec la tâche de priorité 46. Test rouge d'abord.

## Journal

Détail daté, le plus récent en dernier.

- 2026-12-01, vérification d'un écart entre les textes et le jeu (E12, D962, D133, D141) : QUESTION POSÉE. D962 précise D941, qui précise D133 : aucun des deux ne dit remplacer Planter le pavois (encore exigé par D331), la Sape ou le passage par-dessus le mur ; mais D962 et sa fiche (Q-voies-effets-valeurs-1415, réponse « Valeurs actuelles (Recommended) ») croyaient le GDD muet sur la voie Pierre, alors que D133 la décrit : le lien entre les deux n'a donc pas été tranché. Dans le jeu, aucun de ces effets n'existe : les trois règles Pierre (HOLSpecEffects.as:79, 84 et 89) ne sont appelées que par leurs tests, PaviseCrossbowman n'a que sa ligne de table et son déblocage (HOLSpecUnlock.as:17), et UnitTypes.csv n'a ni Frère maçon ni Beffroi. Vérifié par lecture seulement.
