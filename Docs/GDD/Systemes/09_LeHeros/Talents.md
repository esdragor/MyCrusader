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

## Avancement

### Talents du héros *(`TalentsInProgress.md`)*

- Reste : adaptation de l'IA aux sceaux repérés codée mais DÉSACTIVÉE (variable `hol.AI.TalentAdapt` FAITE en script, défaut 0, FARAMIR-1451 : rouge 3e723b77d, correctif 86e2c1238, DANS main ; éclairage des héros adverses absent) ; (collecte de textes `HOLTalentTree,Later` faite : en/fr/ja présents dans `Game.po` / `Game.archive`, vérifié 2026-11-09) ; effets des rangées 7-9 et courbe d'XP (après le prototype) ; *Étendard du rempart* et *Double étendard* (briques absentes) ; liste des passifs pris (TQ5) faite et validée (icônes)
- Talents, T4b *Mains du guérisseur* : fait ; les 2 vérifications de la règle (GetHealRatePercent : aura + talent = 120, sinon 100) sont faites en script (c4c07ae44, DANS main, vert d'emblée) ; reste le cas des bannières : le code lit déjà les bannières comme sources d'aura (HOLHealProcessor.cpp:362-373) mais SANS test, et le processeur de soin est Mass (AdvanceSteps du banc script ne lance aucun processeur Mass) : test C++ à ajouter à HeroTalent.HealersHands (Moine à 11 m de la bannière, héros mort = 1,2 x la base ; à 13 m = base) dans le lot C++ (FARAMIR-1423)

## Tâches

## Journal

Détail daté, le plus récent en dernier.
- 2026-12-09 14:3x (FARAMIR-1423, aube-1520 @ c4c07ae44, sans C++) : T4b, 2 vérifications de la règle faites : Test_HeroAbilityHealersHandsPercent (HOLHeroAbility_Test.as, 5 asserts sur GetHealRatePercent via HOLHeroAbilityRead), quick_check -Parts tests du worktree 2773/2773 PASS (14:31), AUCUN rouge possible (la règle était déjà juste ; une mutation exige un build C++). Cas des bannières : non fait, C++ requis (le Moine soigne dans le processeur Mass UHOLHeroSubsystem/HOLHealProcessor, que le banc script ne fait pas tourner) ; plan : dans FHOLHeroTalentHealersHandsTest, après le cas « héros mort, sans bannière = base », appeler Heroes->PlantBanner(0, <point>) (niveau 4 pour la bannière : SetXP, héros vivant d'abord) PUIS tuer le héros (CurrentHealth = 0) et mesurer Gain à 11 m de la bannière (attendu 1,2 x Base) et à 13 m (Base) ; à ranger dans le lot C++ de la séance. Aucune décision de design (la bannière est source d'aura, comme au combat).
- 2026-12-09 15:0x FARAMIR-1451 (aube-1520, sans C++ : FConsoleVariable de script, cf. HOLDawnPowers.as:5) : variable hol.AI.TalentAdapt (défaut 0) = l'interrupteur de l'adaptation de l'IA, lue par HOLAITalent::AdaptSwitch() dans UHOLAIBrain::ThinkTalent (la constante AdaptEnabled disparaît) ; rouge 3e723b77d VU 14:59 (tests 2773/2774, Test_AITalentAdaptSwitchIsTheConsoleVariable), correctif 86e2c1238 (tests 2774/2774 à 15:05) ; reste : éclairage des héros adverses (ScoutedBuilds rend RIEN), essai de l'adaptation par l'utilisateur ; branche aube-1520 non intégrée
- 2026-12-09 20:09 VERIF-WORKTREES (session principale, sans code) : les branches aube-1520 (Faramir) et templiers-1520 (Elrond) n ont plus aucun commit absent de main (git cherry main <branche> = 0, diff main...<branche> vide ; shas cites verifies par git merge-base --is-ancestor) ; les mentions "non integree" / "PAS dans main" / "NON COMPILE" de l Avancement et des Taches sont corrigees.
