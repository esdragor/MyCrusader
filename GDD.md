# GAME DESIGN DOCUMENT — HEROES OF LIBERTY

**Version 0.5** — Préproduction
Remplace `RTS_Fantasy_GDD_v0.1.txt`, `v0.2_CORRIGE.txt` et `v0.2_FINAL.txt`.

> **Convention :** les points marqués ⚠️ **[Qxx]** ne sont pas encore tranchés. Ils renvoient à la liste des questions ouvertes (§ 20). Chaque réponse validée est consignée dans le **journal des décisions** (§ 21), puis reportée dans le corps du document.

> **Sous-documents (`Docs/GDD/`) :** un sujet qui a son document a ses règles et ses nouvelles décisions dans ce document seulement ; le GDD n'a qu'un lien. `Historique/` garde les anciennes décisions et la review telles quelles.

---

## 0. Résumé exécutif

**Genre :** RTS fantasy compétitif en temps réel.

**Références de sensation :** Age of Empires, Stronghold Crusader, Battle for Middle-earth.

**Phrase directrice :**

> « Un RTS fantasy classique dans lequel ton héros fait évoluer ta civilisation, commande ton armée, peut affronter directement les héros ennemis, et doit survivre à un champ de bataille qui peut lui-même changer. »

Le joueur dirige une civilisation fantasy complète : économie, infrastructure, technologies, armée et territoire. Au centre de cette civilisation se trouve un **héros-commandant** qui progresse pendant la partie.

- Le **niveau du héros** détermine le potentiel de développement de la civilisation, sans constituer un système d'âges classique. Les bâtiments donnent accès aux technologies concrètes, les ressources les financent.
- Les héros peuvent se **défier en duel**. Le héros vaincu meurt et devient indisponible pendant une durée limitée ; son niveau et ses acquis restent intacts.
- La **carte évolue** via des événements mondiaux (éruption, tempête, incendie, séisme…) qui créent des décisions stratégiques, pas seulement des effets visuels.

**Identité propre — trois éléments :**

1. Héros persistants et progression de civilisation.
2. Duels de héros à fort impact mais non obligatoires.
3. Champ de bataille dynamique et évolutif.

---

## 1. Piliers de design

**PILIER 1 — LE RTS AVANT TOUT**
Le joueur doit pouvoir jouer comme à un RTS traditionnel : récolter, construire, produire, rechercher, explorer, composer son armée, combattre, contrôler le terrain, détruire l'adversaire.
Le système de héros ne doit jamais remplacer la profondeur macro/micro du RTS.

**PILIER 2 — LE HÉROS COMME COMMANDANT**
Le héros est un multiplicateur de puissance et une représentation du développement de la civilisation. Il ne doit pas pouvoir gagner une bataille entière à lui seul dans la majorité des situations.

**PILIER 3 — LA PROGRESSION SANS SYSTÈME D'ÂGES CLASSIQUE**
Le joueur ne clique pas simplement sur « passer à l'âge suivant ». Le développement résulte de l'interaction :
`Niveau du héros + Infrastructure + Technologies + Ressources`

**PILIER 4 — LA MORT EST UNE PUNITION, PAS UN RESET**
Un héros mort crée une fenêtre de faiblesse. Il ne fait pas perdre plusieurs minutes de progression permanente.

**PILIER 5 — ASYMÉTRIE FORTE MAIS LISIBLE**
Les factions doivent être réellement différentes : économie, composition d'armée, technologie, rythme, rôle du héros, mécanique signature. Une faction ne doit pas être une autre faction avec des statistiques modifiées.

**PILIER 6 — LA CARTE EST UN SYSTÈME**
Le terrain n'est pas une décoration. Ressources, passages, points stratégiques et événements doivent modifier les décisions du joueur.

### Ce que le jeu ne doit pas devenir

- un MOBA avec construction de base ;
- un RPG avec une armée décorative ;
- un jeu de duel avec une économie ;
- un RTS où les événements aléatoires jouent à la place du joueur.

**Cœur :** `ÉCONOMIE + INFRASTRUCTURE + ARMÉE + POSITIONNEMENT + HÉROS + ÉVÉNEMENTS`
Le joueur doit toujours gagner parce qu'il a mieux commandé sa civilisation que son adversaire.

---

## 2. Fantasme du joueur

Le joueur doit se sentir souverain d'une civilisation en pleine montée en puissance. Il doit pouvoir raconter après une partie :

> « Mon héros a commencé comme un jeune commandant, puis a gagné de l'expérience, j'ai développé ma capitale, débloqué une nouvelle infrastructure, constitué une armée spécialisée, mon héros a défié celui de l'ennemi, je l'ai vaincu, puis un volcan s'est réveillé et a coupé la moitié de la carte. J'ai profité de cette fenêtre pour attaquer sa base. »

Le jeu doit produire ce type d'histoires émergentes.

---

## 3. Boucles de jeu

- **Macro :** Explorer → Récolter → Construire → Produire → Développer → Rechercher → Étendre → Combattre → Adapter → Répéter
- **Héros :** Agir → Gagner de l'XP → Monter de niveau → Débloquer du potentiel → Développer le commandement → Prendre davantage de risques → Duel / mort / victoire → Continuer sa progression
- **Stratégique :** Information → Décision → Investissement → Timing → Engagement → Conséquence → Nouvelle information

---

## 4. Structure d'une partie

**Durée cible *(décision D02)* :** **25 à 35 minutes en 1v1** (référence d'équilibrage). En équipes, les parties s'allongent naturellement (estimation : 35 à 50 minutes).

**Repères de rythme pour une partie 1v1 de 30 minutes** (calculés à partir de la durée cible, à valider en test) :

| Repère | Valeur indicative |
|---|---|
| Ouverture → Développement | ~ 5 min |
| Premier vrai conflit | ~ 10-12 min |
| Dernier palier de civilisation (héros niveau 9, joueur actif) | ~ 20-23 min, soit environ 70-80 % de la partie |
| Événements mondiaux majeurs | 1 à 2 par partie (au prototype : seulement avec l'option Catastrophe, D398) |
| Fenêtre de récupération du héros | ≈ 40 s (niveau 1) à ≈ 110 s (niveau 10), soit 2 à 6 % de la partie (D25) |

| Phase | Objectifs | Rôle du héros |
|---|---|---|
| **1. Ouverture** | lancer l'économie, explorer, identifier les ressources, sécuriser la base, choisir un premier plan de développement | relativement vulnérable ; l'économie est prioritaire |
| **2. Développement** | augmenter la production, construire les bâtiments militaires, premières technologies, contrôler les ressources contestées, première armée | commence à avoir un impact réel |
| **3. Conflit** | attaquer, défendre, harceler, contrôler les expansions, chercher les ouvertures, provoquer ou accepter un duel | premiers gros pics de puissance |
| **4. Domination / Crise** | sécuriser les ressources rares, technologies avancées, exploiter les faiblesses, gérer les événements de carte | commandant majeur |
| **5. Fin de partie** | supériorité militaire ou économique, faire tomber le forum adverse et tenir sa ruine jusqu'à sa dernière vie (D347, D348), empêcher le retour de l'adversaire | — |

---

## 5. Économie

Contenu : **[Économie](Docs/GDD/Systemes/05_Economie.md)**.

---

## 6. Construction et base

Contenu : **[Construction et base](Docs/GDD/Systemes/06_ConstructionEtBase.md)**.

---

## 7. Unités, combat et contrôle

Contenu : **[Unités, combat et contrôle](Docs/GDD/Systemes/07_UnitesCombatEtControle.md)**.

---

## 8. Carte

Contenu : **[Carte](Docs/GDD/Systemes/08_Carte.md)**.

---

## 9. Le héros

Contenu : **[Le héros](Docs/GDD/Systemes/09_LeHeros.md)**.

---

## 10. Duel de héros

Contenu : **[Duel de héros](Docs/GDD/Systemes/10_DuelDeHeros.md)**.

---

## 11. Technologies

Contenu : **[Technologies](Docs/GDD/Systemes/11_Technologies.md)**.

---

## 12. Événements mondiaux

Contenu : **[Événements mondiaux](Docs/GDD/Systemes/12_EvenementsMondiaux.md)**.

---

## 13. Factions

### 13.1 Principes

Chaque faction possède une **identité mécanique principale** :

| Faction | Identité | Point fort (timing) |
|---|---|---|
| Ordre de l'Aube | discipline / honneur / défense : **tenir et protéger** (D87) | forte défense, milieu de partie |
| Légions Noires | mort / corruption / recyclage des pertes | attrition, combats prolongés |
| Enfants du Dragon | adaptation / éléments ; **sans bêtes** *(D149)* | adaptation, contrôle |
| Cercle de l'Ombre | information / subversion / pièges | information, harcèlement |
| Héritiers du Feu | élite / qualité / faible population | armée réduite, puissance individuelle |
| Templiers *(D87)* | croisade / guerre sainte : **partir en croisade** | offensive *(D130)* : solides en continu, **sommet pendant une croisade** |

**Question de validation pour chaque faction :** « Qu'est-ce que cette faction fait que les cinq autres ne font pas ? »

Une mécanique de faction doit modifier les décisions du joueur, pas seulement ajouter des statistiques ou une ressource.

L'équilibrage ne cherche pas à rendre les factions identiques : chacune est forte à un moment différent. Les timings diffèrent, mais les opportunités de victoire restent comparables.

**Structure d'identité *(décision D31)* : une mécanique signature forte, plus une particularité économique légère.**

- **Mécanique signature :** le cœur de la faction. Elle modifie les décisions militaires et stratégiques.
- **Particularité économique :** **une seule règle**, légère, souvent portée par une variante (D20) ou un bâtiment. Ce n'est ni un système, ni une ressource (§ 5.2).

| Faction | Mécanique signature | Particularité économique *(D39, D66 à D73)* |
|---|---|---|
| Ordre de l'Aube | Honneur | **Sanctuaire** *(D67)* : les fermes dans son rayon produisent plus (économie compacte et défendable) |
| Légions Noires | Cadavres / Nécroflux | **Zombie** *(D66)* : travailleur bon marché, sans nourriture, plus lent ; unités des Légions moins chères |
| Enfants du Dragon | Adaptation élémentaire | **Économie élémentaire** *(D68, D72)* : chaque *Nid élémentaire* bonifie la collecte de la ressource de son élément ; effets cumulés, élément changeable gratuitement avec délai |
| Cercle de l'Ombre | Subversion | **Marché noir** *(D69)* : échange de ressources au marché à un meilleur taux |
| Héritiers du Feu | Élite globale *(D39)* : toute la faction fait la même chose, en mieux | peu de travailleurs, mais chacun collecte nettement plus |
| Templiers *(D87)* | **Appel à la croisade** *(D88)* : une cible annoncée, une armée de croisade composée selon les commanderies | **[Frère convers](Docs/GDD/Factions/Templiers/FrereConvers.md)** *(D91)* ; une croisade réussie rapporte énormément d'or |

**Prototype :** Honneur + règle économique de l'Aube ; cadavres + Zombie pour les Légions.

**Septième faction prévue *(D849)* : l'Illustre Théâtre.** Concept validé, à faire **après les six autres** ; elle n'entre pas encore dans les tableaux ci-dessus. Concept : `Docs/Concept_Faction_Theatre_2026-11-18.md`.

### 13.2 Ordre de l'Aube

Contenu : **[Ordre de l'Aube](Docs/GDD/Factions/OrdreDeLAube.md)**.

### 13.3 Légions Noires

Contenu : **[Légions Noires](Docs/GDD/Factions/LegionsNoires.md)**.

### 13.4 Enfants du Dragon

Contenu : **[Enfants du Dragon](Docs/GDD/Factions/EnfantsDuDragon.md)**.

### 13.5 Cercle de l'Ombre

Contenu : **[Cercle de l'Ombre](Docs/GDD/Factions/CercleDeLOmbre.md)**.

### 13.6 Héritiers du Feu

Contenu : **[Héritiers du Feu](Docs/GDD/Factions/HeritiersDuFeu.md)**.

---

### 13.7 Templiers *(décision D87)*

Toutes les règles des Templiers : **[Templiers](Docs/GDD/Factions/Templiers.md)**.

---

## 14. Victoire, modes et momentum

Contenu : **[Victoire, modes et momentum](Docs/GDD/Systemes/14_VictoireModesEtMomentum.md)**.

---

## 15. Interface

Contenu : **[Interface](Docs/GDD/Systemes/15_Interface.md)**.

---

## 16. Orientation technique

Contenu : **[Orientation technique](Docs/GDD/Systemes/16_OrientationTechnique.md)**.

---

## 17. Prototype minimum viable

Avant de créer les six factions complètes :

| Élément | Quantité |
|---|---|
| Factions | 2 |
| Héros | 1 par faction |
| Unités | *proposition* : Paysan, Lancier, Homme d'armes, Archer, Arbalétrier, Cavalier léger (Cavalier lourd hors prototype, sauf besoin). Variantes : Zombie (Légions, D66), Hallebardier (Aube, D79) |
| Unités emblématiques *(D82)* | **au moins 2 par faction** : Chevalier Vertueux + Moine Lumineux (Aube) ; Guerrier Damné + Nécromancien + **Spectre Assassin** *(D394)* (Légions). Ce n'est pas un plafond : d'autres peuvent s'ajouter si de bonnes idées apparaissent. Archer de l'Aube prévu après. |
| Siège *(D77)* | **Bélier** (palier 1) + **Mangonneau** (palier 2) : de quoi tester toute la boucle fortifications / siège de D23 et D24 (portes, segments abattus, cible prioritaire sur rempart, chute des occupants) |
| Ressources | 4 |
| Forum | 1 |
| Bâtiments économiques *(D83, D84)* | maison, camps de collecte (bois, pierre, or), moulin (D346), ferme, marché (D70) ; *Sanctuaire* pour l'Aube (D67) |
| Bâtiments militaires | Caserne, Champ de tir, Écurie, Atelier de siège (D128 ; un bâtiment unique possible au tout début du développement, données conçues pour le découpage) ; *Chapelle* (Moine Lumineux, D211, D212) ; *Nécropole* (Nécromancien, D338). Emblématiques : depuis le bâtiment de leur catégorie (Chevalier Vertueux, Guerrier Damné et Spectre Assassin : Caserne, D395) |
| Bâtiments technologiques | Forge (palier 1), Académie (palier 2) (§ 11.1) |
| Fortifications | murs de pierre praticables, porte, tour (D24) |
| Niveaux de héros | 1 à 6 (paliers 0, 1 et 2) |
| Duel | 1 |
| IA *(D421, D422)* | simple, mais elle joue chaque système du prototype (§ 14.4) ; Facile, Normal, Difficile et évolutive (D329), sans triche |
| Système de mort / résurrection | 1 |
| Événement volcanique | **1** *(D205, revient au prototype pour l'option Catastrophe ; révise D28)* |
| Mode et options *(D205, D366, D389)* | mode **Standard** (le forum à vies, D347 à D360) + options **Nomade**, **Régicide**, **Catastrophe** (D204) et **Carte explorée** (D389) ; mode ***Diplomatie*** entre humains (D366 à D376) |

**Objectif :** tester si le jeu est amusant AVANT d'investir dans le contenu.

**Factions du prototype *(décision D11)* : Ordre de l'Aube et Légions Noires.** Contraste maximal (défense, discipline et soin contre attrition, invocations et malédictions). L'Honneur de l'Ordre sert à tester les règles du duel ; les cadavres des Légions testent une mécanique de faction sans ressource spéciale.

### 17.1 Tests prioritaires

1. **Héros :** est-il important sans être obligatoire ?
2. **Mort :** est-elle suffisamment punitive ?
3. **Résurrection :** le délai crée-t-il une fenêtre intéressante ?
4. **Duel :** apporte-t-il une vraie décision ou devient-il une obligation ?
5. **Progression :** le niveau donne-t-il une sensation de progression sans ressembler à un système d'âges ?
6. **Économie :** les ressources créent-elles suffisamment de décisions ?
7. **Armée :** les combats restent-ils intéressants sans le héros ?
8. **Volcan** *(au prototype, D205)* **:** l'événement crée-t-il une opportunité plutôt qu'une frustration ?
9. **Snowball :** un avantage est-il puissant sans devenir irréversible ?
10. **Factions :** chaque faction offre-t-elle une façon réellement différente de jouer ?

**Comment on les mesure *(D723 à D729)* :** rapport de partie sur disque (JSON + CSV, secondes de jeu), questionnaire de fin de partie par joueur (ces dix questions + trois générales, notées de 1 à 5), onglet « Héros et duels » à l'écran de statistiques, lanceur de lots IA contre IA, et **fiche de valeurs** générée depuis un registre (`Valeurs.md`), chaque indicateur affiché à côté de l'attendu du GDD quand il en donne un ; le verdict reste celui de l'utilisateur. Dossier de développement : `PlaytestInProgress.md` (PT0 à PT8).

### 17.2 Roadmap de conception

1. Prototype RTS minimal.
2. Économie + bâtiments + production.
3. Combat + contre-unités.
4. Héros + XP + niveaux.
5. Mort + résurrection.
6. Duel.
7. Technologies liées au niveau du héros.
8. Premier événement mondial : le volcan, au prototype (D205, D208) ; les suivants après validation du prototype (D209).
9. Deuxième faction complète.
10. Tests de matchup.
11. Six factions.
12. Polish, UI, effets, audio, contenu.

---

## 18. Risques de design

| # | Risque | Solution |
|---|---|---|
| 1 | **Héros trop puissant** : s'il tue trop d'unités seul, le jeu devient un MOBA avec une base RTS. | Le héros amplifie une armée plutôt que la remplacer. Puissance offensive plafonnée à ~5-6 unités standard ; sa force est défensive (résistance héroïque, D17), pas destructrice. |
| 2 | **Duel obligatoire** : si perdre un duel signifie perdre la partie, tous les joueurs seront forcés d'y participer. | Le duel crée une fenêtre de puissance, pas une condition de victoire. |
| 3 | **Progression trop proche d'un système d'âges** : si chaque niveau débloque exactement une nouvelle génération d'unités. | Progression du héros distincte des paliers (D04) ; chaque palier = tronc commun + spécialisation choisie (D07) ; bâtiments, technologies et choix du joueur déterminent le développement. |
| 4 | **Héros trop facile à remplacer** : une résurrection trop rapide ôte toute valeur à la mort du héros. | Créer une vraie fenêtre de vulnérabilité. |
| 5 | **Mort trop punitive** : une récupération trop longue rend la partie frustrante. | Tester plusieurs durées et mesurer leur impact sur le taux de retour. |
| 6 | **Événements aléatoires frustrants** : une éruption qui détruit une base sans possibilité de réaction. | Télégraphie + préparation + contre-jeu. |
| 7 | **Factions trop complexes** : cinq ressources et quinze systèmes uniques par faction. | Une mécanique signature forte par faction. |

---

## 19. Critères de succès

Le jeu est réussi si :

1. un joueur comprend les bases en quelques minutes ;
2. la profondeur apparaît progressivement ;
3. le héros est important mais pas indispensable ;
4. la mort du héros est stressante sans être catastrophique ;
5. les duels créent des moments mémorables ;
6. les factions se jouent réellement différemment ;
7. l'économie reste aussi importante que l'armée ;
8. les événements de carte créent des décisions ;
9. une partie peut être retournée sans que le comeback soit automatique ;
10. le joueur termine une partie avec l'impression d'avoir vécu une histoire.

---

## 20. Questions ouvertes

Classées par ordre de résolution : les premières conditionnent les suivantes.

**Cadre**
- ~~**Q01** — Cible joueurs~~ → **tranchée (D01)**.
- ~~**Q02** — Durée cible d'une partie 1v1~~ → **tranchée (D02)**.
- ~~**Q03** — Population maximale~~ → **tranchée (D03)**.

**Héros et progression**
- **Q04** — ~~Nombre de niveaux~~ (tranché, D04) ; reste la courbe d'XP par niveau, à régler en test.
- ~~**Q05** — Répartition de l'XP~~ → **tranchée (D05)**.
- ~~**Q06** — XP pendant la récupération~~ → **tranchée (D06)**.
- ~~**Q07** — Paliers, talents, équipement~~ → **tranchée (D07, D08, D09)** ; équipement supprimé (D102).
- ~~**Q08** — Héros des factions~~ → **tranchée (D10 à D57)** : ~~Nombre de héros par faction~~ (D10 : un seul) ; ~~héros du prototype~~ (D12, D13) ; ~~capacités ultimes~~ (D36) ; ~~héros des Enfants du Dragon~~ (D41) ; ~~déblocage des capacités RTS~~ (D42) ; ~~déblocage du kit de duel~~ (D43) ; ~~héros du Cercle de l'Ombre~~ (D44, D45) ; ~~héros des Héritiers du Feu~~ (D46) ; ~~duel du Seigneur-Dragon~~ (D49, D50) ; ~~répartition des capacités du Seigneur-Dragon~~ (D51) ; ~~déblocage et 3ᵉ capacité du Paladin~~ (D52) ; ~~3ᵉ capacité et ultime du Seigneur Damné~~ (D53 à D55) ; ~~unités emblématiques relevées~~ (D56) ; ~~ordre *Moisson* / *Sacrifice*, héros jamais relevés~~ (D57).

**Armée et base**
- ~~**Q09** — Socle et matrice de contres~~ → **tranchée (D20, D21, D62)** : pas d'unité anti-héros.
- ~~**Q10** — Modèle de construction~~ → **tranchée (D22)**.
- ~~**Q11** — Place du siège~~ → **tranchée (D23, D24)**.

**Commandement et mort**
- ~~**Q12** — Force du commandement~~ → **tranchée (D26)**.
- ~~**Q13** — Récupération et résurrection~~ → **tranchée (D25)**. Valeurs à régler en test.

**Duel**
- ~~**Q14** — Contrôle du duel~~ → **tranchée (D14)**.
- ~~**Q15** — Coût d'un refus de duel~~ → **tranchée (D16)**.
- ~~**Q16** — Bénéfice propre au duel~~ → **tranchée (D15, D17, D35)**. Effets de victoire des 5 factions tranchés (D35, D45, D47, D49).
- ~~**Q17** — Zone compatible et interventions~~ → **tranchée (D18)**.
- ~~**Q18** — Défi du Chevalier Vertueux~~ → **tranchée (D19)**.

**Technologies et événements**
- ~~**Q19** — Déblocage et répartition des technologies~~ → **tranchée (D07, D27)**.
- ~~**Q20** — Déclenchement des événements~~ → **tranchée (D28)**.

**Factions**
- ~~**Q21** — Identité mécanique et économique~~ → **tranchée (D31)**. Les règles économiques précises restent des pistes.
- ~~**Q22** — Limites des effets de perte de contrôle (Cercle de l'Ombre)~~ → **tranchée (D37, D44)** : conversion définitive = capacité 3 de la Voix, *Serment de l'Ombre*.
- ~~**Q23** — Unités des Héritiers du Feu ; Ferveur nécessaire ?~~ → **tranchée (D38, D39)**.
- ~~**Q24** — Factions du prototype~~ → **tranchée (D11)**.

**Carte**
- ~~**Q25** — Terrain et combat~~ → **tranchée (D23, D33, D40)**.
- ~~**Q26** — Monstres neutres~~ → **tranchée (D32)**.

**Technique et contrôle**
- ~~**Q27** — Contrôles et raccourcis~~ → **tranchée (D30)**.
- ~~**Q28** — Niveau du héros dans GAS~~ → **tranchée (D34)**.
- ~~**Q29** — Modèle réseau~~ → **tranchée (D29)**.
- ~~**Q30** — Résistance du héros face aux unités~~ → **tranchée (D17, D62)** : pas de contre-mesure « tueuse de héros ».

---

## 21. Journal des décisions

Contenu : **[Journal des décisions](Docs/GDD/Historique/21_JournalDesDecisions.md)**.

---

## 22. Reprise de la review

Contenu : **[Reprise de la review](Docs/GDD/Historique/22_RepriseDeLaReview.md)**.

Prochain numéro de décision : lancer `Tools\AutoJourney\next_decision.ps1` (plus de compteur écrit à la main).
