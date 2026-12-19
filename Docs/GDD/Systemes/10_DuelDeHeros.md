[GDD](../../../GDD.md) > Duel de héros

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

## 10. Duel de héros

Le duel est une interaction volontaire entre deux héros. Il ne constitue pas une condition obligatoire de victoire.

### 10.1 Déclenchement

Un héros peut cibler un héros adverse et lancer un défi. Le duel est une proposition de risque, pas une obligation permanente.

**Conditions de base proposées :**

- les deux héros sont vivants ;
- les deux héros sont dans une zone compatible avec le duel ;
- un héros en récupération ne peut pas défier ;
- un héros déjà en duel ne peut pas être défié ;
- certaines capacités ou certains événements peuvent empêcher temporairement un duel.

**L'adversaire peut accepter ou refuser *(décision D80)*.** La réponse est définitive : pas de retrait après coup.

- **Fenêtre de réponse :** ~5 à 8 s (indicatif), signalée par une alerte sonore et visuelle.
- **Fenêtre de défi à l'écran *(décision D117, demande de l'utilisateur)* :** un défi reçu ouvre une **fenêtre dans l'interface** (popup), impossible à manquer.
  - Contenu : portrait et niveau du héros qui défie, ses sceaux et talents clés visibles (D103), barre du temps de réponse restant ; boutons **Accepter** et **Refuser**, chacun avec un raccourci clavier.
  - La fenêtre **ne met pas le jeu en pause** et ne bloque pas le reste de l'écran : le joueur peut continuer à donner des ordres pendant qu'il décide. Un bouton ou un raccourci centre la caméra sur le duel proposé.
  - Le défi est aussi signalé sur la minimap. Le joueur qui défie voit de son côté un indicateur « défi envoyé » avec le même compte à rebours.
  - Détails de présentation indicatifs, à valider en test.
- **Accepter :** le duel commence immédiatement ; le cercle de duel (D18) se pose entre les deux héros.
- **Refuser, ou ne pas répondre à temps :** c'est un **refus**, avec ses coûts (*Hésitation*, Honneur pour l'Aube). Ignorer un défi n'est jamais gratuit, sauf si le héros défié se met à l'abri pendant la fenêtre de réponse (il entre dans le rayon d'un forum, ou sort de la vue du défieur) : le défi tombe alors sans coût pour lui *(D591)*.
- **Celui qui défie ne peut pas annuler** son défi : son temps de recharge de défi est consommé.

**Coût du refus *(décision D16)* : une petite pénalité de moral.**

- Refuser applique *Hésitation* aux unités de celui qui refuse (jamais les Paysans, D705, D709), autour de son héros : un malus de moral **nettement plus faible que *Démoralisé*** (§ 10.5), pendant environ 20 à 30 s.
- La hiérarchie est : **duel perdu > refus > duel gagné**. On refuse quand on pense perdre le duel, on accepte quand on pense le gagner ou quand le malus tomberait au pire moment.
- **Anti-harcèlement :** chaque héros a un temps de recharge sur ses défis (indicatif : 2 à 3 min), pour qu'on ne puisse pas cumuler les refus imposés à l'adversaire.
- **Selon la faction *(D81)* :** une seule exception : l'Ordre de l'Aube perd en plus de l'Honneur s'il refuse (D76). Toutes les autres factions, Cercle de l'Ombre compris, paient la même *Hésitation*.

**Bénéfice propre au duel *(décision D35)* :** basculement de moral commun + effet de victoire propre à chaque faction (§ 10.5).

### 10.2 Arène

Le duel a lieu directement sur la carte, pour éviter d'en faire un mini-jeu séparé qui déconnecte le joueur du RTS. La caméra peut mettre l'affrontement en avant, mais la partie continue autour.

**Duel protégé *(décision D18)* :**

- **Pendant le duel, les deux héros ne peuvent être ciblés que l'un par l'autre.** Rien d'autre ne peut les toucher : unités, tours, autres héros, capacités, événements mondiaux.
- La bataille continue normalement autour ; les auras des deux héros restent actives (D14).
- Un **cercle de duel** visible, de rayon court, matérialise l'affrontement.
- **Parties à plusieurs :** un héros ne peut être que dans un seul duel à la fois, et aucun troisième héros ne peut intervenir. Pas de 2 contre 1.

**Zone compatible :**

- les deux héros sont à courte distance l'un de l'autre et visibles l'un pour l'autre ;
- **pas de duel dans le rayon de défense d'un centre principal**, pour qu'on ne puisse pas dueller sous ses propres tours. **Précisé *(D403)*** : le forum principal **de n'importe quel joueur** (à soi, allié ou ennemi), même en ruine (D351) ; **les centres secondaires ne comptent pas** (sinon le boom de D384 mettrait une base entière à l'abri des défis).

### 10.3 Contrôle et kit de duel *(décision D14)*

**Duel semi-automatique tactique.**

- **Le héros attaque automatiquement.** Le joueur gère :
  - une **posture** : offensive / défensive / équilibrée ;
  - **4 capacités de duel** avec temps de recharge : la parade commune et 3 capacités propres, plus l'ultime de duel au niveau 10 (D119).
- **Les attaques fortes sont annoncées** par une animation de préparation (~0,5 à 1 s). Cela permet de lire et de contrer malgré la latence du réseau (modèle client-serveur, D29).
- **Arbitrage d'attention :** le joueur peut détourner les yeux pour gérer sa base pendant le duel, mais un duel suivi attentivement se gagne plus souvent.
- **L'IA** joue les duels avec les mêmes temps de réaction qu'un humain, sans réflexes surhumains. **Ses décisions de duel *(décision D423)*** : elle estime ses chances (niveau, PV, recharges du kit, héros contre héros) et les **pondère par le moment** : ce que coûterait un refus maintenant (*Hésitation* en pleine bataille, Honneur pour l'Aube) et ce que rapporterait une victoire ici (*Triomphe* sur son armée proche). Elle **défie juste avant ou pendant un combat**, accepte un duel serré quand un refus tomberait au pire moment, et se sert du duel **comme protection** quand son héros est en danger. Le curseur « choix des duels » (D422) règle la justesse de son estimation (en Facile, elle se trompe souvent) ; dans l'arène, son temps de réaction et son taux d'erreur suivent le niveau.

**Pendant un duel :**

- les **capacités RTS actives** du héros sont remplacées par son **kit de duel** ;
- son **aura de commandement reste active**, puisqu'il est physiquement sur la carte.

**Gabarit commun des kits *(décision D119)* : une parade commune, 3 capacités propres, l'ultime.**

- **Parade (commune aux six héros) :** touche fixe, courte fenêtre ; elle **réduit fortement** une attaque forte annoncée, **sans l'annuler**, et a une courte recharge. Sa fenêtre dépend de la posture (D118). Toute attaque annoncée peut donc être lue et contrée, quel que soit le héros, IA comprise.
- **3 capacités propres :** elles portent le style du héros (attaques, défenses, mobilité, contrôle, au choix de chaque héros). Une capacité propre peut **améliorer la parade** (riposte du Paladin) ou **la tromper** (feintes de la Voix).
- **Ultime de duel :** au niveau 10 (D43).
- **Le triangle repose sur la parade :** la feinte trompe la parade, la riposte l'améliore, l'agression la sature.
- ⚠️ Vigilance : la parade commune ne doit pas éclipser les défenses propres ; elle reste imparfaite (réduction partielle, recharge).

**Déplacement *(décision D120)* : contact automatique.** Les deux héros restent au corps à corps sans action du joueur ; on ne se déplace dans le cercle qu'avec une **capacité propre** (bond, recul, charge). Regarder sa base ne coûte pas de terrain ; la mobilité devient une signature de certains héros (la Voix, le Dragon), pas un acquis de tous.

Le kit de duel est séparé du kit RTS.

**Déblocage *(décision D43)* : kit de duel complet dès le niveau 1, sauf l'ultime de duel, débloqué au niveau 10.**

- Du niveau 1 au niveau 9, le niveau donne un avantage de **statistiques** en duel, pas d'**outils** : un héros en retard de quelques niveaux garde une vraie chance s'il lit mieux son adversaire.
- Au niveau 10, l'ultime de duel s'ajoute : c'est la récompense de fin de progression, en miroir de l'ultime RTS.
- Le prototype (niveaux 1 à 6) teste donc le kit de duel complet, sans ultime de duel.
- ⚠️ **Point de vigilance :** un héros de niveau 10 a un outil de plus que son adversaire. L'ultime de duel doit rester puissant mais lisible et contrable (annoncé, comme les attaques fortes), pour ne pas décider seul l'issue d'un duel. À régler en test.

**Postures *(décision D118)* :** on change de posture en un clic, à tout moment ; c'est le geste de base du duel, même quand le joueur regarde ailleurs (« je gère ma base, je passe en défensive »).

| Posture | Effet |
|---|---|
| **Offensive** | plus de dégâts, fenêtres de défense (parade, riposte) plus courtes |
| **Équilibrée** | valeurs de référence |
| **Défensive** | moins de dégâts, fenêtres de défense plus larges |

Valeurs à régler en test. Exception : le Seigneur-Dragon remplace les trois postures par trois éléments (D49).

**Le duel teste :** timing, lecture de l'adversaire, gestion des temps de recharge et de la posture, connaissance du héros.

**Exemple sur les héros du prototype :** le Paladin-Commandant (riposte) gagne en posture défensive en contrant les attaques annoncées. Le Seigneur Damné (agression, drain de vie) gagne en maintenant la pression sans s'exposer aux contres. Hors prototype, la Voix du Cercle de l'Ombre (feintes, D45) ferme un triangle : la feinte bat la riposte, l'agression bat la feinte, la riposte bat l'agression. Les autres styles : montée en Chaleur pour le Champion Héritier (D47), duel élémentaire pour le Seigneur-Dragon (D49), *La Règle* (l'inébranlable) pour le Grand Maître des Templiers (D99).

### 10.4 Durée

Objectif de prototype : **30 à 90 secondes**.

Assez long pour permettre la lecture de l'adversaire, l'usage de plusieurs capacités, des décisions de positionnement et un retournement potentiel. Pas assez long pour déconnecter les joueurs du RTS : la partie continue pendant le duel.

Un duel trop court devient une animation de burst ; trop long, un mini-jeu qui prend le dessus sur le RTS. La durée réelle sera validée par les tests.

**Temps écoulé (D18) :** si aucun héros n'est tombé à la durée maximale, le duel se termine **sans vainqueur**. Les deux héros survivent, sans récompense, et le temps de recharge des défis s'applique.

### 10.5 Issue

- **Victoire :** héros adverse mort, temps de récupération déclenché, le gagnant reste actif.
- **Défaite :** héros mort, récupération, progression conservée.

**Récompense propre au duel *(décisions D15, D17, D35)* :**

La valeur principale du duel vient de D17 : c'est la manière normale et la plus sûre d'abattre un héros. La récompense ci-dessous s'y ajoute.

- **Basculement de moral (commun à toutes les factions).** À la fin du duel, les unités alliées du vainqueur (jamais les Paysans, des deux côtés, D705, D709) dans un rayon autour du duel reçoivent *Triomphe* (bonus de moral et d'attaque), et celles du perdant subissent *Démoralisé*. Durée indicative : 30 à 45 s.
- **Bonus d'XP de duel** modéré pour le vainqueur.
- **Effet de victoire propre à la faction** du vainqueur, un seul par faction :
  - **Ordre de l'Aube :** gros gain d'Honneur et recharge immédiate de la *Bannière de l'Aube*.
  - **Légions Noires :** un *Champion damné* temporaire (~45 s) surgit du corps du héros vaincu, et la *Moisson* est portée immédiatement à son maximum de cumuls. Le Champion damné est un serviteur générique, pas le héros vaincu : la règle « jamais les héros » (D37, D57) est respectée.
  - **Cercle de l'Ombre *(D45)* :** *Voix usurpée*, la Voix prend l'aura du héros vaincu pour sa propre armée (~45 s).
  - **Héritiers du Feu *(D47)* :** *Armes chauffées à blanc*, les alliés proches du Champion Héritier ont des armes incandescentes (~45 s).
  - **Templiers *(D100)* :** *La gloire du Temple*, un rang de gloire pour un contingent de la croisade (permanent, plafonné ; sans or).
  - **Enfants du Dragon *(D49)* :** *Furie du wyrm*, le dragon fond sur l'armée adverse proche et combat seul (~30 s, plafonné), puis le Seigneur-Dragon peut remonter sans délai de bascule.
- **Garde-fous :** effets temporaires (§ 10.6) et de valeur comparable d'une faction à l'autre ; le Champion damné a une puissance plafonnée et une durée courte, pour ne pas faire boule de neige. Valeurs à régler en test.
- **Technique :** l'effet de victoire est un `GameplayEffect` (ou une capacité) référencé dans le HeroData de chaque faction, appliqué par le serveur à la fin du duel.
- **Usage visé :** le duel est un outil tactique, idéalement lancé juste avant ou pendant une bataille.
- **Duel comme protection** *(acquis avec D18)* : pendant le duel, rien d'autre ne peut cibler les héros, ce qui permet à un joueur en infériorité militaire de régler le sort des héros sans exposer son armée.

**Pistes écartées pour le moment** (à reconsidérer plus tard ou pour un mode dédié) : enjeux déclarés par celui qui défie (lourd en interface et pour l'IA), trophée personnel sur le vainqueur, basculement d'un point stratégique, récupération allongée après une mort en duel.

### 10.6 Principes de balance

Le duel doit être : risqué, lisible, court, spectaculaire, optionnel, important.

Le joueur doit toujours peser : « Est-ce que je peux me permettre de risquer mon héros maintenant ? »

Le duel ne doit pas devenir une obligation de build. Le joueur doit pouvoir gagner sans duel. *Exception assumée et mesurée :* l'Aube perd de l'Honneur en refusant (D76) ; cette perte reste modérée.

Le gain principal doit être **temporaire** (« j'ai gagné un avantage maintenant ») et non permanent (« j'ai supprimé définitivement ton développement »).

## Décisions

**D590** (Duel — Les deux héros tombent en même temps, 2026-11-01, § 10) : **DU-Q1 = A** (réponse de l'utilisateur, conforme à la recommandation) : si les deux héros tombent exactement au même instant, **les deux meurent**, tous deux en récupération ; personne n'a de *Triomphe*, d'XP de duel ni d'effet de faction. Le duel est perdu des deux côtés et la prise de risque reste punie. Déjà codé (`bDoubleKnockOutBothFall` vrai par défaut). Écartés : B (personne ne meurt, les deux à 1 PV comme un temps écoulé) ; C (le dernier à avoir touché gagne). Précise § 10. Journal : `DuelInProgress.md`.

**D591** (Duel — Le défié se met à l'abri pendant la réponse, 2026-11-01, § 10.1) : **DU-Q2 = A** (réponse de l'utilisateur, conforme à la recommandation) : si le héros défié se met à l'abri pendant la fenêtre de réponse (il entre dans le rayon d'un forum, ou sort de la vue du défieur), **le défi tombe sans coût pour le défié** (ni *Hésitation* ni Honneur) ; la recharge du défieur reste consommée, il est puni d'avoir mal choisi son moment. Codé derrière `FHOLDuelSettings.LostConditions` (`DropsFree` par défaut) : la réponse lève le caractère provisoire. Écartés : B (le défi tient, le duel peut démarrer sous les tours d'un forum, ce que D403 voulait éviter) ; C (compté comme refus avec ses coûts). Précise D403. Journal : `DuelInProgress.md`.

**D592** (Duel — Rayon de la zone anti-duel, 2026-11-01, § 10.1) : **DU-Q3 = A** (réponse de l'utilisateur, conforme à la recommandation) : le « rayon de défense » du forum principal où l'on ne peut pas dueller (D403) est de **25 m (2 500 cm)** autour du forum principal de n'importe quel joueur, même en ruine (`FHOLDuelSettings.ForumZoneRadiusCm`) : on ne défie qu'à plus de 25 m de tout forum principal. Les héros du prototype partent à ~16 m de leur forum, donc dans la zone au début. Écartés : B (15 m) ; C (la portée de tir réelle du forum, le forum ne tirant pas encore). Précise D403. Journal : `DuelInProgress.md`.

## Avancement
- ESSAIS-1515 (2026-12-19 15:0x) : essai celeborn_duel_en PAS DONNABLE (RECETTE-1355, main b70eeebe5) : fenetre de defi en anglais vue (7 s, Accept / Refuse, aucun mot francais, duel lance apres clic) mais chapitres du tutoriel sautes par hol.Tutorial.Chapter et deplacement par hol.Units.Move (GESTE interne), 144 s : LOGIQUE SEULEMENT ; ja non rejoue.

### Duel de héros *(GDD § 10, `DuelInProgress.md`)*

- Reste : capacités propres des héros (D121, D122), récompenses de fin de duel (étape D7) : moral, Honneur, XP, gloire de croisade et recharge de la Bannière de l'Aube (SAURON-V4B, sauron-v4b-1410, après_commit PASS 3051/3051) branchés (`HOLDuelLedger.as`), effets de faction restants (Champion damné et *Moisson*...) non trouvés dans `Script/Duel` (à vérifier), textes de la fenêtre localisés (CELEBORN-1155), ordre d'origine non repris après `ClearCircle` (à vérifier)
- GLORFINDEL-1445 : kit du Juge (Riposte, Coup de bouclier, Sentence, Fautes) branche a HOLDuelLedger (un kit par emplacement, SetJudge, PressParry, StrongHitOn, ShieldBashBy, SentenceBy, FaultsOf) et a l IA (HOLAIDuel::JudgeMove) en script, branche juge-ledger-1445 (worktree Glorfindel, sur paladin-juge-1400), rouge 14:54 (2870/2879, d035e3818) puis vert 15:04 (2879/2879, 530145a80) ; reste : le match qui appelle SetJudge au choix des heros et les degats reels (porte C++ : TYPES_A_EXPOSER), IssueAIDuelJudgeMove (C++) pour que HOLAIBrain joue le coup, etat attaque forte en preparation, affichage des Fautes, Verdict

## Tâches
- [ ] {prio:313 wt:Celeborn} (CELEBORN-1155 FAIT sur la branche tuto-chapitres-1322, commits 971032ef6 rouge puis 21abcf02e correctif, DANS main via integ-1500 b8215609b (DLL de Celeborn a jour 16:20, CELEBORN-1550 non lance : gate) ; reste : rouge vu a l'execution, gather de localisation, jeu a l'ecran en en/ja) (script, bug de localisation vu par GLORFINDEL-1453 le 2026-12-17, Tutoriel D1067) Fenêtre de duel : « Accepter » / « Refuser » restent en français en anglais et en japonais (Script/UI/HOLGameScreenScript.as:428 et 434, FText::FromString) : textes localisés fr / en / ja (fill_po.py, Game.po), vérifier les autres textes de la fenêtre (titre, compte à rebours, défi envoyé). Test rouge d'abord (traductions lues dans Game.po, comme Test_HowToPlay Translations).
- [x] {prio:65 wt:Sauron} (FAIT SAURON-V4B 2026-12-19 14:3x sur sauron-v4b-1410 : rouge bc1634530 vu 14:21 (3050/3051), correctif 10e2729dc, after_commit PASS build 42 s, tests 3051/3051 ; liaison C++ UHOLHeroSubsystem::ResetBannerCooldown(Slot) ; Duel / Aube, D35) Victoire en duel de l Aube : recharge immediate de la Banniere de l Aube du vainqueur (HOLDuelRewards::BannerResetSlotsOfEnded + ApplyBannerResets, appeles par HOLDuelLedger a cote de l Honneur). Reste : fusion de la branche dans main.
- [ ] {prio:66 wt:libre} (script puis C++, Duel / Aube, D121, D43, D119 ; GLORFINDEL-1445 : regles + Ledger + IA en script faits sur juge-ledger-1445) Reste du Juge : le match appelle SetJudge (hero Paladin) et passe les degats reels par StrongHitOn / ShieldBashBy / SentenceBy (porte C++, TYPES_A_EXPOSER), l IA joue JudgeMove en duel (IssueAIDuelJudgeMove, C++), etat attaque forte en preparation, cumuls de Fautes visibles, Verdict. Test rouge d abord.

## Journal

Détail daté, le plus récent en dernier.
Ancien journal (archivé tel quel) : [DuelInProgress.md](../../../Docs/Archive/Journaux/DuelInProgress.md).
- 2026-12-10 relevé suivi / code (relevé complet, étape 7b) : 2 ajoutées (prio:65, prio:66).
- 2026-12-13 GLORFINDEL-1400 : prio:66 Kit du Juge, Script/Duel/HOLDuelJudge.as (+ _Test.as, 9 tests) sur paladin-juge-1400 : Riposte = parade commune + contre-attaque 60 % + 1 Faute (max 5) ; Riposte ratee (fenetre close sans parade) = exposition 800 ms, +50 % de degats subis ; Coup de bouclier = coup 40 %, recharge 6 s, interrompt une attaque forte en preparation sauf cible non interruptible (D99) ; Sentence = consomme toutes les Fautes, 50 % + 50 % par Faute. Valeurs a regler en test (Preset). Commits 3c73d8241 (rouge) puis le correctif. Non fait : branchement au HOLDuelLedger / HOLAIDuel, affichage des Fautes, Verdict.
- 2026-12-13 GLORFINDEL-1445 : prio:66 suite, kit du Juge branche en script sur juge-ledger-1445 : HOLDuelLedger (Judges + JudgeSlots par emplacement, remis a neuf au debut du duel, Tick du Juge dans AdvanceDuelsScript, PressParry / StrongHitOn / ShieldBashBy / SentenceBy / FaultsOf / IsExposed / JudgeViewOf) ; HOLAIDuel::JudgeMove (coup de bouclier si une attaque forte interruptible se prepare et le coup est pret, Sentence a 3 Fautes ou 1 Faute contre un adversaire sous 30 % de PV, sinon attend ; reglages SentenceMinFaults / FinisherHealthPercent). 9 tests script (HOLDuelLedgerJudge_Test.as 6, HOLAIDuelJudge_Test.as 3) : rouge d035e3818 vu 14:54 (2870/2879), vert 530145a80 vu 15:04 (2879/2879). Non fait : appel de SetJudge par le match, ordre IA vers le Ledger (C++), etat attaque forte en preparation, affichage des Fautes, Verdict.
- 2026-12-18 11:59 CELEBORN-1155 (prio:313, worktree Celeborn, branche tuto-chapitres-1322) : fenetre de duel localisee (fr / en / ja) : nouveau Script/UI/HOLDuelWindowTexts.as (NSLOCTEXT HOLDuelWindow : Accept, Refuse, TitleIncoming, TitleSent, Timer), HOLGameScreenScript.as BuildDuelWindow / ShowDuel l'utilisent, 5 entrees ajoutees a Game.po en / ja et a fill_po.py. Tests Script/UI/HOLDuelWindowTexts_Test.as : rouge 971032ef6 (non lance dans l'agent), correctif 21abcf02e. Reste : gather de localisation (compile les .locres), rouge vu, regarder la fenetre en en / ja.
- 2026-12-18 20:15 CELEBORN-2005 (prio:313, worktree Celeborn, branche tuto-duel-1940) : autre texte du duel non localise trouve : la consigne du chapitre Heros et duel (HOLTutorialChapters,Instruction_Duel) disait « Accepter » en en / ja alors que le bouton est desormais Accept / 受ける ; Game.po en / ja + fill_po.py corriges ; test Test_TutorialDuelInstructionNamesRealButton (HOLDuelWindowTexts_Test.as) : rouge 082d45cd1 (non lance dans l agent), correctif 07c236aa6. Reste : gather de localisation (recompile les .locres, editeur), rouge vu a l execution, fenetre a l ecran en en / ja.
- 2026-12-19 10:22 CELEBORN-0950 (prio:313, worktree Celeborn, branche celeborn-duel-0950, sans C++ : fenetre = HOLGameScreenScript.as -> HOLDuelWindowTexts.as, tout en script) : ROUGE VU 10:02 : arbre remis a l etat d avant 21abcf02e (HOLGameScreenScript.as + Game.po en / ja), quick_check -Parts tests 3041/3044, exactement Test_DuelWindowScreenUsesTexts, Test_DuelWindowTranslations et Test_TutorialDuelInstructionNamesRealButton (sortie Docs/Rapports/0-CELEBORN-0950-red.txt), arbre remis ensuite (git status propre). FENETRE VUE A L ECRAN en en et en ja (scenarios celeborn_duel_en / celeborn_duel_ja, commits c82fc4718 + f5b292815, play.ps1 -Hidden -Culture, vrai clic DuelAcceptButton) : en = The hero of player 2 challenges you to a duel / 7 s / Accept / Refuse ; ja = titre, 7 secondes et deux boutons en japonais ; aucun mot francais ; la consigne du chapitre 7 nomme le meme bouton. Gather deja fait (2140). Reste prio:313 : rien (fermable). Non fait : prio:312 Echap au vrai clavier sur Apprendre / Comment jouer (hol.UI.Key Escape existe), pad physique.
- 2026-12-19 14:35 SAURON-V4B (prio:65, worktree Sauron, branche sauron-v4b-1410, raison C++ : liaison a exposer au script) : victoire en duel de l Aube = Banniere rechargee a l instant. C++ : UHOLHeroSubsystem::ResetBannerCooldown(Slot) (UFUNCTION, BannerCooldownMs a 0 + CooldownEndSteps, la banniere plantee et le cri intacts) + test HOLHeroAbilityMatchTests ; script : HOLDuelRewards::BannerResetSlotsOfEnded (vainqueur avec bFactionEffect et jauge de l Aube) / ApplyBannerResets, branche dans HOLDuelLedger.AdvanceDuelsScript. Rouge bc1634530 VU 14:21 (tests 3050/3051, Test_BannerResetGoesToTheDawnWinnerOnly), correctif 10e2729dc, after_commit PASS build 42 s, tests 3051/3051. Reste : la ligne Avancement ci-dessus (recharge de la Banniere non trouvee) est obsolete ; Champion damne et Moisson restent. Branche prete, non fusionnee.
- 2026-12-19 15:33 CELEBORN-V5-1515 (prio:313) : DEJA FAIT ET DANS main, rien a recoder : texte et correctif 971032ef6 / 21abcf02e, consigne du chapitre 07c236aa6, gather fa47ffafa (git merge-base --is-ancestor : tous dans main), 3 tests rouges vus 3041/3044 (CELEBORN-0950), .locres en / ja contiennent HOLDuelWindow, fenetre vue en fr / en / ja (CELEBORN-0950 et ESSAIS-1515). La ligne prio:313 est fermable ; suite prise : test script du correctif de focus du titre (prio:312, journal de Tutoriel.md).
