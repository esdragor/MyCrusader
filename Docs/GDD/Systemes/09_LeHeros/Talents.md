# 9.6 Talents *(D08, D103, D104, D105, D194)*

[GDD](../../../../GDD.md) > [Le héros](../09_LeHeros.md) > Talents

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

## Règle

**Décision D08 : un arbre de talents entièrement propre à chaque faction.** Les familles, la structure et le contenu sont spécifiques. Ordre de l'Aube *(D106)* : les trois Serments, Gardien / Capitaine / Champion (§ 13.2). Légions Noires *(D112)* : les trois Rites, Moisson / Charnier / Effroi (§ 13.3). Templiers *(D101)* : Croisade / Chevalerie / Trésor / Les Citadelles. Enfants du Dragon *(D153)* : Le Ciel / La Lignée / La Mue (§ 13.4). Cercle de l'Ombre *(D163)* : La Lame / Le Miroir / La Toile (§ 13.5). Héritiers du Feu *(D173)* : Le Marteau / L'Enclume / La Flamme (§ 13.6).

Le héros gagne environ **8 points de talent** par partie (niveaux 2 à 9, D04).

**Rangées 7 à 9 *(décision D194)* : continuité des rangées 4 à 6.** Elles modifient des capacités, avec une valeur comparable dans chaque rangée. Cibles : la **capacité 3** (niveau 7), les capacités plus anciennes et le **contenu fixe** de la faction (jamais une spécialisation). **Aucun talent sur l'ultime** (inactif avant le niveau 10). Le contenu du palier 3 ne peut être visé qu'à partir de la rangée 9 (niveau 9). Pas de talent mort. Il ne peut pas prendre toutes les améliorations : le choix crée une spécialisation.

**Forme de l'arbre *(décision D103)* : des rangées avec seuils de famille** (hybride entre *Heroes of the Storm* et un arbre à profondeur).

- **Une rangée par niveau** (niveaux 2 à 9) : le joueur y choisit **1 talent parmi 3**, chacun rattaché à une famille (code couleur). Le choix est rapide et lisible, même en plein combat.
- **Les familles récompensent la constance :**
  - **3 talents** pris dans une même famille donnent son **sceau**, un bonus passif marquant ;
  - **5 talents** donnent son **talent clé**, qui transforme une capacité ou l'aura du héros (exemple indicatif : *Relève impie* lève aussi des Squelettes).
- **Le dilemme de chaque niveau :** prendre le meilleur talent de la rangée, ou rester fidèle à sa famille pour atteindre le sceau puis le talent clé.
- Avec 8 points, le maximum est **un talent clé et un sceau** (5 + 3), ou deux sceaux et deux talents isolés.
- **Prototype (niveaux 1 à 6, 5 points) :** le talent clé n'est atteignable qu'en restant dans une seule famille du niveau 2 au niveau 6.
- **Lisibilité pour l'adversaire :** les sceaux et talents clés obtenus sont visibles sur la fiche du héros, en l'inspectant *(D203)*, ce qui donne de la valeur à l'éclairage, comme les spécialisations de palier (D07).
- **IA :** un profil de build désigne une famille principale et une famille secondaire. **Adaptation *(décision D424)*** : le profil est **tiré au début de la partie** ; la famille principale reste la sienne, mais l'IA **choisit sa spécialisation de palier contre ce qu'elle a éclairé** de l'armée adverse et peut **garder un point en réserve** (D105) pour répondre à un sceau ou un talent clé repéré. Le curseur de difficulté règle l'adaptation (Facile : aucune ; Difficile : bonne). **Table de contres et profil (D662)** : voir D662 (archétypes armée / héros / tenue, secondaire après 5 talents). **Conduite du héros *(décision D425)*** : le profil décide aussi de son rôle (voir § 9.8).
- Contenu à écrire par faction : environ 24 talents (8 rangées × 3), 3 sceaux et 3 talents clés.

**Nombre de familles *(décision D104)* : 3, sauf exception templière.** Les Templiers gardent leurs 4 familles (D101) : leurs rangées proposent **4 talents**, un par famille, avec les mêmes seuils (3 et 5). Contenu templier : 32 talents, 4 sceaux, 4 talents clés. Vigilance : plus d'options par rangée, plus de risque d'une option dominante, à surveiller en test.

**Moment du choix *(décision D105)* : réserve libre.**

- Le point de talent reste **en réserve sans limite de temps** et se dépense quand le joueur le veut, y compris pendant la récupération du héros mort.
- Les rangées se remplissent **dans l'ordre** (celle du niveau 2 avant celle du niveau 3). L'effet est immédiat.
- Un **rappel** reste affiché tant qu'un point n'est pas dépensé, avec un bouton **« choix conseillé »** qui prend en un clic le talent de la famille la plus remplie.
- Garder un point permet de **s'adapter** après avoir éclairé l'adversaire (spécialisation, sceau, talent clé), ce qui renforce la valeur de l'éclairage voulue par D103.

**Garde-fous proposés**, pour que 6 arbres différents restent lisibles et équilibrables :

- même nombre de points disponibles et **même structure** pour toutes les factions : rangées par niveau, seuils de sceau et de talent clé (D103). Seul le nombre de talents par rangée varie : 3, ou 4 chez les Templiers (D104) ;
- chaque arbre permet au moins un build orienté **commandement** (le héros comme multiplicateur, pilier 2) et un build orienté **duel / combat personnel** ;
- chaque arbre propose au moins une voie **stratégique** : vision, économie, mobilité ou autre, selon l'identité de la faction ;
- chaque arbre reflète la mécanique signature de sa faction (§ 13).

Ancienne proposition commune, à garder comme grille de référence pour vérifier les 6 arbres :

- **Commandant :** auras, efficacité des formations, vitesse de déplacement de l'armée, moral, résistance.
- **Guerrier :** survie, dégâts, duel, capacités personnelles.
- **Stratège :** vision, reconnaissance, capacités tactiques, économie, mobilité, soutien.

Au prototype, seuls les arbres des 2 factions retenues sont conçus : Ordre de l'Aube et Légions Noires (D11).

## Décisions

**D775** (§ 9 et § 15, icônes des talents, 2026-11-12, réglage du 2026-11-11 sur l'essai `talents_icons_compare`) : **les talents ont de vraies icônes, du même style que les icônes des capacités**, dans l'Arbre de talents et dans le bloc du héros. Écartées : A (cases teintées avec le nom) et B (pastilles-lettres). Le scénario `talents_icons_compare` est à refaire ; provisoire noté dans `Placeholders.txt`. Dossier : `TalentsInProgress.md`.

> Note de lecture (découpage des docs, D775) : La phrase « Le scénario est à refaire ; provisoire noté dans `Placeholders.txt` » est périmée : icônes faites le 2026-11-13 (`Q-talents-icons` = A, D983), ligne retirée de `Placeholders.txt`, essai `talents_icons_compare` joué OK les 2026-11-14 et 2026-11-16.

**D618** (Arbres de talents — Un point sur une rangée sans talent actif est pris, et le dit, 2026-11-01, § 9.6) : **TQ5 = A** (réponse de l'utilisateur, conforme à la recommandation ; déjà codé) : au prototype, un point peut être dépensé sur une rangée sans talent actif (rangées 3, 5 et 6, faute de Moines, de Lumière sacrée et de Chevaliers) ; le talent est **pris quand même** et le jeu l'écrit en doré : « pas encore actif dans ce prototype ». En jeu : 3 des 5 points ne changent encore rien, mais le joueur le sait tout de suite ; l'ordre de remplissage des rangées (D105) est inchangé. **Exigence de l'utilisateur, sans choix à faire** : les talents passifs pris doivent être **listés et consultables après l'achat**, une icône par talent pris et, au survol, un texte (nom et effet) ; c'est ce qui manquait à son essai (« mes deux points n'ont rien changé »). Écartés : B (garder le point en réserve sur une rangée vide, les sceaux deviendraient hors de portée au prototype) ; C (inventer un effet simple par rangée vide, à voir talent par talent quand les briques existent). Précise D105 et D194. Journal : `TalentsInProgress.md`.

> Note de lecture (découpage des docs, D618) : « Rangées 3, 5 et 6 » sans talent actif et « 3 des 5 points ne changent encore rien » sont périmés, sans décision numérotée : le code (`HOLHeroTalent::HasEffect`, `HOLHeroSheet.h`) donne un effet aux talents du Capitaine des rangées 2, 3 (*Mains du guérisseur*, T4b), 4 et 9 ; la mention s'affiche pour chaque talent sans effet. La liste des talents pris est faite et validée (icônes : D775).

**D983** (Talents, cadre des icônes, § 9 et § 15, précise D775 ; 2026-11-13 17:45, réponse à `Q-talents-icons`, dans la conversation, remplace « A trancher » de 17:35) : **A : « Bordure de la couleur de la famille (fond sombre comme les capacités, liseré bleu / or / rouge) »**, « les 24 icônes telles que dessinées » ; retouches de « Pas de l'Aube » et « Escorte du champion » non demandées. Écartés : B (disque de la couleur de la famille), C (coin de la couleur). Essai `talents_icons_compare` joué OK les 2026-11-14 et 2026-11-16.

## Valeurs actuelles (lues dans le code)

Relevé du 2026-12-22 (FARAMIR-2245b, lecture seule, docs seulement). Chemins sous `Script/Talents/` sauf mention. Résumé : le code applique D103 à D105 et D194 (une rangée par niveau de 2 à 9, 1 talent parmi 3, sceau à 3, talent clé à 5, réserve libre) ; **4 des 24 talents ont un effet** (tous de la famille Capitaine) ; **le sceau et le talent clé ne sont que des compteurs** (aucun bonus lu). L'arbre templier à 4 familles est traité dans [Talents des Templiers](../../Factions/Templiers/Talents.md).

  - **Structure** : rangées 2 à 9 (`HOLTalentRules.as:11-13`), 3 familles (`:16`, `FamilyCount = 3` ; jumeau C++ `Source/HeroesOfLiberty/Simulation/HOLHeroSheet.h:141-145`), sceau 3 et talent clé 5 (`:19-20`). 1 point par niveau de 2 à 9, 8 au plus (`PointsEarned`, `:27-30`) ; réserve sans limite de temps (`PointsAvailable`, `:33-36`) ; rangées dans l'ordre (`NextRow`, `:39-45`) ; refus hors famille 0 à 2, sans rangée ou sans point (`CanPick`, `:48-55`). Familles de l'Aube : 0 Gardien, 1 Capitaine, 2 Champion (`HOLHeroSheet.h:148-150`).
  - **Prototype** : niveau maximal 6 (`Source/HeroesOfLiberty/Simulation/HOLHeroXPRules.h:32`, `MaxLevel = 6`), donc **5 points** (rangées 2 à 6) et un talent clé atteignable seulement en restant dans une famille (`CanStillReachKey`, `HOLTalentRules.as:114-118`). La fenêtre montre pourtant les rangées 2 à 9 : celles au-delà du niveau 6 sont grisées « plus tard, niveau N », jamais prenables (`HOLTalentTree.as:80-93`, `LaterNote` `:73-76`). **Décidé, non codé** (D1101, D1111, D1116, `XpEtNiveaux.md`, tâche prio:52) : niveau maximal 10, les stats à chaque niveau de 2 à 10 et 1 point de talent à chaque niveau de 2 à 9, le niveau 10 aucun (D1116) : 8 points, un par rangée de l'arbre (2 à 9) ; `PointsEarned` plafonne déjà à 8 (`HOLTalentRules.as:27-30`).
  - **Choix conseillé** (D105) : la famille la plus remplie ; à égalité, la famille du talent le plus récent (`AdvisedFamily`, `HOLTalentRules.as:122-136`, noté « TQ1, provisoire » `:120-121`) ; aucune famille avant le premier talent.
  - **Les 24 talents** (noms `HOLTalentNames.as:8-59`, effets en toutes lettres `:61-112`, mêmes noms que `Tools/Data/Talents.csv`, 24 lignes). **Gras = effet codé.**

| Rangée | Gardien (0) | Capitaine (1) | Champion (2) |
| --- | --- | --- | --- |
| 2 | Moisson bénie | **Boucliers levés** | Lame bénie |
| 3 | Vigie de l'Aube | **Mains du guérisseur** | Endurance du croisé |
| 4 | Étendard du rempart | **Pas de l'Aube** | Cri du défi |
| 5 | Remparts de lumière | Grâce abondante | Contre parfait |
| 6 | Double étendard | Frères d'armes | Escorte du champion |
| 7 | Bannière bénie | Charge disciplinée | Fer de lance |
| 8 | Rempart éternel | Ordre serré | Sentence publique |
| 9 | Jugement des assiégeants | **Renforts aguerris** | Verdict des armes |

  - **Les 4 effets codés** (`HOLHeroSheet.h:175-179`, `HOLHeroTalent::HasEffect` : famille Capitaine, rangées 2, 3, 4 et 9 ; test `HeroTalent.EffectTable`, `Source/HeroesOfLiberty/Tests/HOLHeroTalentOrderTests.cpp:110-132`) : *Boucliers levés*, +1 armure aux unités de l'Aura (`GrantsAuraArmor`, `HOLHeroSheet.h:153`, lu par `HOLCombatProcessor.cpp:1284`) ; *Mains du guérisseur*, soins des Moines dans l'aura +20 % (`GrantsHealBonus`, `:165`, lu par `HOLHealProcessor.cpp:391`) ; *Pas de l'Aube*, la formation de Serrez les rangs avance à 50 % de sa vitesse en gardant sa réduction (`GrantsDawnStep`, `:159`, lu par `HOLCombatProcessor.cpp:1285`) ; *Renforts aguerris*, +1 Chevalier dans l'escouade des Renforts (`Script/Factions/HOLDawnReinforcements.as:50-54` et `:57-59`, rangée 9 = 8e choix, famille 1). Les trois premiers lisent le Capitaine **par position du choix** (1er, 2e, 3e), pas par la table.
  - **Les 20 autres** sont « nommés, comptés pour les sceaux et les clés, sans effet » (D194) : l'infobulle ajoute « (pas encore actif dans ce prototype) » (`HOLTalentNames.as:115-118`, `HOLTalentPanel.as:147-153`) ; forme de l'infobulle « Nom — effet » (`HOLTalentTree.as:35-38`). Valeurs des textes : toutes indicatives (« ~15 s », « ~0,5 s », « ~8 s », « ~30 s », « −15 % », « +30 % », « −20 % », « +50 % », « +25 % », « +15 % / +10 % », « +10 % de PV ») ; seuls +1 armure, +20 % de soins, 50 % de vitesse et +1 Chevalier ont un point d'application dans le code.
  - **Sceau et talent clé** : `HasSeal` / `HasKey` / `SealCount` / `KeyCount` (`HOLTalentRules.as:78-110`) ne comptent que les familles à 3 et à 5 talents (lus par la fiche publique du héros et par l'IA) ; je n'ai trouvé dans le code relu aucun bonus de sceau ni transformation de talent clé.
  - **IA** (`HOLAITalent.as`, appelée par `Script/AI/HOLAIBrain.as:844-872`, `ThinkTalent`, depuis `:721`) : au début de la partie elle tire une famille principale parmi celles qui ont un effet dans les rangées 2 à 6 (`EffectFamilies` `:42-58`, `DrawMain` `:61-68`) : **toujours le Capitaine** aujourd'hui ; elle y met chaque point dès qu'il est gagné (`Choose` `:72-77`), puis une famille secondaire tirée (`DrawProfile` `:81-92`) après 5 talents sur la principale (`ChooseFor` `:96-101`), ce que les 5 points du prototype n'atteignent jamais. Adaptation aux sceaux repérés (D424, D662) : `ChooseAdapted` `:214-239`, table des archétypes `AnswerFamily` `:143-175`, **désactivée** (`hol.AI.TalentAdapt` = 0, `:11` et `:109-112`) ; l'IA ne repère aucun héros (`ScoutedBuilds` renvoie une liste vide, `:128-132`). Difficile garde un point en réserve dès le niveau 6 (`HoldFromLevel = 6`, `:135`, D424 « après le niveau 5 »).

### A valider

  - **Sceau et talent clé sans contenu** : D103 les veut « un bonus passif marquant » et « une transformation de capacité ou de l'aura », et le GDD annonce 3 sceaux et 3 talents clés à écrire par faction ; le code ne fait que les compter. À confirmer : le contenu des 3 sceaux et des 3 talents clés de l'Aube est-il le prochain lot, ou reste-t-il après le prototype ?
  - **20 talents sur 24 sans effet** : aucun talent du Gardien ni du Champion, aucune rangée 5 à 8, n'agit. Conséquence : l'IA tire toujours le Capitaine, et un joueur qui prend un autre chemin ne gagne que des compteurs. À confirmer : l'ordre de codage des effets (D194 : « pas de talent mort ») et si le prototype doit en coder au moins un par famille.
  - **Difficile avec adaptation allumée** : à partir du niveau 6 le code garde le dernier point tant que l'IA n'a repéré aucun sceau et qu'il lui reste un seul point (`HOLAITalent.as:232-236`) ; comme `ScoutedBuilds` est vide, **une IA Difficile n'y dépenserait jamais son 5e point** (donc jamais son talent clé) une fois `hol.AI.TalentAdapt` = 1, le 5e point arrivant justement au niveau 6 maximal. Sans effet aujourd'hui (interrupteur à 0). À confirmer : une réserve qui ne se débloque jamais est-elle voulue, ou faut-il lever la réserve au niveau maximal ?
  - **Égalité du conseil** : la règle « la famille du talent le plus récent » (`HOLTalentRules.as:120-121`) est marquée provisoire (TQ1) ; D105 dit seulement « la famille la plus remplie ». À confirmer : la règle de l'égalité.
  - **Rangées au-delà du niveau 6** : la fenêtre les affiche grisées (« plus tard, niveau N ») alors que le jeu complet n'a pas encore de niveau 7 à 9 ; D194 les décrit comme décidées. À confirmer : les montrer au prototype (état actuel) ou les masquer.
  - **Commentaires périmés du code** (à corriger par un agent de code, non touchés ici) : `HOLAITalent.as:2-4` dit que seuls *Boucliers levés* et *Pas de l'Aube* ont un effet (il y en a 4 depuis *Mains du guérisseur* et *Renforts aguerris*) ; `HOLTalentTree.as:1-3` parle d'une fenêtre de 5 rangées alors que `MakeWithLater` en montre 8.
  - **Valeurs à comparer au § 13.2** : les 24 effets de `HOLTalentNames.as:61-112` n'ont pas été relus ligne à ligne contre les textes de D111 et D195 dans ce relevé.

## Avancement

### Talents du héros *(`TalentsInProgress.md`)*

- Reste : adaptation de l'IA aux sceaux repérés codée mais DÉSACTIVÉE (variable `hol.AI.TalentAdapt` FAITE en script, défaut 0, FARAMIR-1451 : rouge 3e723b77d, correctif 86e2c1238, DANS main ; éclairage des héros adverses absent) ; (collecte de textes `HOLTalentTree,Later` faite : en/fr/ja présents dans `Game.po` / `Game.archive`, vérifié 2026-11-09) ; effets des rangées 7-9 et courbe d'XP (après le prototype) ; *Étendard du rempart* et *Double étendard* (briques absentes) ; liste des passifs pris (TQ5) faite et validée (icônes)
- Talents, T4b *Mains du guérisseur* : fait ; les 2 vérifications de la règle (GetHealRatePercent : aura + talent = 120, sinon 100) sont faites en script (c4c07ae44, DANS main, vert d'emblée) ; reste le cas des bannières : le code lit déjà les bannières comme sources d'aura (HOLHealProcessor.cpp:362-373) mais SANS test, et le processeur de soin est Mass (AdvanceSteps du banc script ne lance aucun processeur Mass) : test C++ à ajouter à HeroTalent.HealersHands (Moine à 11 m de la bannière, héros mort = 1,2 x la base ; à 13 m = base) dans le lot C++ (FARAMIR-1423)
- FARAMIR-2245b 2026-12-22 (docs seulement, sans C++, faramir-v3-2245 inchangee) : section « Valeurs actuelles (lues dans le code) » ecrite, 7 points A valider ; 4 talents sur 24 ont un effet, sceau et talent cle sans contenu

## Tâches

## Journal

Détail daté, le plus récent en dernier.
- 2026-12-09 14:3x (FARAMIR-1423, aube-1520 @ c4c07ae44, sans C++) : T4b, 2 vérifications de la règle faites : Test_HeroAbilityHealersHandsPercent (HOLHeroAbility_Test.as, 5 asserts sur GetHealRatePercent via HOLHeroAbilityRead), quick_check -Parts tests du worktree 2773/2773 PASS (14:31), AUCUN rouge possible (la règle était déjà juste ; une mutation exige un build C++). Cas des bannières : non fait, C++ requis (le Moine soigne dans le processeur Mass UHOLHeroSubsystem/HOLHealProcessor, que le banc script ne fait pas tourner) ; plan : dans FHOLHeroTalentHealersHandsTest, après le cas « héros mort, sans bannière = base », appeler Heroes->PlantBanner(0, <point>) (niveau 4 pour la bannière : SetXP, héros vivant d'abord) PUIS tuer le héros (CurrentHealth = 0) et mesurer Gain à 11 m de la bannière (attendu 1,2 x Base) et à 13 m (Base) ; à ranger dans le lot C++ de la séance. Aucune décision de design (la bannière est source d'aura, comme au combat).
- 2026-12-09 15:0x FARAMIR-1451 (aube-1520, sans C++ : FConsoleVariable de script, cf. HOLDawnPowers.as:5) : variable hol.AI.TalentAdapt (défaut 0) = l'interrupteur de l'adaptation de l'IA, lue par HOLAITalent::AdaptSwitch() dans UHOLAIBrain::ThinkTalent (la constante AdaptEnabled disparaît) ; rouge 3e723b77d VU 14:59 (tests 2773/2774, Test_AITalentAdaptSwitchIsTheConsoleVariable), correctif 86e2c1238 (tests 2774/2774 à 15:05) ; reste : éclairage des héros adverses (ScoutedBuilds rend RIEN), essai de l'adaptation par l'utilisateur ; branche aube-1520 non intégrée
- 2026-12-09 20:09 VERIF-WORKTREES (session principale, sans code) : les branches aube-1520 (Faramir) et templiers-1520 (Elrond) n ont plus aucun commit absent de main (git cherry main <branche> = 0, diff main...<branche> vide ; shas cites verifies par git merge-base --is-ancestor) ; les mentions "non integree" / "PAS dans main" / "NON COMPILE" de l Avancement et des Taches sont corrigees.
- 2026-12-22 23:1x (FARAMIR-2245b, docs seulement, sans C++ : chaine d'appel lue, tout est script sauf HOLHeroSheet.h et HOLCombatProcessor.cpp / HOLHealProcessor.cpp, relus sans modification) : section Valeurs actuelles ajoutee a ce chapitre (structure, prototype 5 points, 24 talents dont 4 codes, IA, 7 points A valider dont : sceau et talent cle sans contenu, 20 talents sans effet, IA Difficile jamais son 5e point si hol.AI.TalentAdapt = 1) ; reste : relecture des 24 textes contre le § 13.2, reponses de l'utilisateur aux points A valider.
- 2026-12-23 11:0x REPONSES-1059 (copie principale, docs seules, sans C++) : D1111 (`XpEtNiveaux.md`) : 1 point de talent par niveau de 7 à 10 comme de 2 à 6 (niveau maximal 10, D1101) ; ligne « Prototype » des valeurs du code complétée (le code garde MaxLevel 6 et 5 points jusqu'à la tâche prio:52 de `XpEtNiveaux.md`) ; doute laissé au codage : 8 rangées (2 à 9) pour 9 points.
- 2026-12-23 11:4x REPONSES-1134 (copie principale, docs seules, sans C++) : D1116 (XpEtNiveaux.md) : le niveau 10 ne donne pas de point de talent ; ligne des valeurs actuelles (prototype, décidé non codé) corrigée : 8 points au plus, un par rangée 2 à 9, plus rien « à relire sans trancher ».
