# 15 Signaux sur la carte *(D386, D784, D821, D825, D860, D870)*

[GDD](../../../../GDD.md) > [Interface](../15_Interface.md) > Signaux sur la carte

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

## Règle

- **Signaux sur la carte *(décision D386)*** : **signaux typés** (Alt + clic glissé du côté du type, sans roue dessinée : D821 ; sur le monde ou la mini-carte) : **Attaque ici**, **Défends ici**, **Besoin d'aide**, **Regroupement**, **Éclaire ici** ; chacun avec sa couleur (D821 ; des pictogrammes restent possibles plus tard), son son et une ligne dans le fil (traduite d'office, fr / en / ja) ; un simple Alt + clic pose un signal neutre. Vus des **alliés seulement** (en *Diplomatie*, des alliés mutuels, D369) ; nombre limité contre le spam (indicatif : 3 toutes les 5 s). Une IA alliée pourra plus tard y réagir.

## Décisions

**D784** (§ 15, signaux sur la carte, précise D386 et D357, 2026-11-12, réponse du 2026-11-12 à `Q-signals`) : **Q1 A : un signal reste 5 s sur la carte** (la fenêtre de la limite de 3 ; le fil garde la trace) ; **Q2 A : un coéquipier éliminé en partie à équipes voit les signaux de son équipe mais n'en pose plus** (il conseille par écrit seulement). Écartés : Q1 B (10 s), C (jusqu'au 4e signal) ; Q2 B (oui comme sa discussion, recommandé et codé par défaut, à changer), C (signal neutre seul). Dossier : `SignalsInProgress.md`.

**D821** (Signaux SG3, § 15, D386, D784, 2026-11-15, réponse à `Q-signals-ui`) : **Q1 A** : **Alt + clic bref** = signal neutre ; **Alt + clic glissé** (plus de 16 px, `hol.Signal.WheelPixels`) = le type de ce côté, dans le sens des aiguilles depuis le haut : Attaque ici, Défends ici, Besoin d'aide, Regroupement, Éclaire ici ; aucune roue dessinée (manière LoL). **Q2 A** : carré arrondi de 10 px, **une couleur par type** (neutre blanc, Attaque rouge, Défends bleu, Besoin d'aide orange, Regroupement vert, Éclaire ici jaune ; `hol.Signal.IconStyle 0`) ; des pictogrammes (B) restent possibles plus tard. Journal : `SignalsInProgress.md`.

> Note de lecture (découpage des docs, D821) : geste et couleurs valables ; le carré fixe de 10 px est remplacé : animé (D825, D860) et trois fois plus petit (D870).

**D825** (Signaux SG3, § 15, D386, D784, D821, 2026-11-16, essai `signals_altclick` joué : REGLAGE) : le geste Alt + clic est bon, mais le signal doit être plus visible : (1) **animé** sur la mini-carte (pas un simple carré fixe : par exemple un anneau qui pulse ou un clignotement, la couleur par type de D821 gardée) ; (2) **visible aussi dans le monde**, au point visé : une **marque au sol** (bannière, « ! », croix... : forme provisoire au choix de l'agent, une par type plus tard) qui dure comme la marque de la mini-carte (5 s, D784) ; (3) **Alt + clic sur la mini-carte** pose aussi le signal, au point de la carte cliqué (même type, même glisser que sur le sol). Journal : `SignalsInProgress.md`.

**D860** (Signaux sur la carte, complète D386 et D825 ; 2026-11-19 ~22:55, réponse de l'utilisateur à l'essai `signals_altclick` : « OK mais REGLAGE : une animation serait bien + clic sur la minimap doit faire la même chose que clic sur le sol ») : la marque du signal au sol est validée ; elle doit être **animée** (forme de l'animation à proposer en balayage, D345), et **Alt + clic sur la mini-carte pose le même signal** qu'Alt + clic au sol, au point correspondant de la carte. `SignalsInProgress.md`.

**D870** (Marque du signal, taille, complète D860 ; 2026-11-20 ~13:05, réponses à `E-signals_altclick` et `E-signals_minimap_alt`, REGLAGE : « divise par 3 la taille et c'est bon, pas besoin de refaire un essai pour valider ») : la marque du signal est **trois fois plus petite** (taille ÷ 3), au sol et sur la mini-carte ; **validée sans nouvel essai**. Fiches : `Docs\Archive\Retours_2026-11-20\E-signals_altclick.md` et `E-signals_minimap_alt.md` ; `SignalsInProgress.md` (H2, H3).

**D981** (Signaux, éliminé en chacun pour soi ou en *Diplomatie* et spectateur pur, § 15, précise D386, D376 et D784 ; 2026-11-13 ~17:10, réponse à `Q-signals-spectators`, dans la conversation) : **A : « Il voit tous les signaux de tous les joueurs (comme il voit toute la carte) »**, pour l'éliminé en chacun pour soi ou en *Diplomatie* comme pour le spectateur pur ; en partie à équipes, D784 ne change pas. Écartés : B (aucun signal), C (seulement ceux de ses anciens alliés).

## Avancement

### Signaux sur la carte D386 *(`SignalsInProgress.md`, dans main 4851635 (2026-11-12))*
### SAURON-1315 / SAURON-1415 (2026-12-18) : son par type de signal recu, branche sauron-signal-son-1315 : rouge VU 14:33 (c35ef2864, tests 2986/2989) puis vert VU 14:39 (ca8fd0fd5, tests 2989/2989), a fusionner


## Tâches
- [x] {prio:206 wt:Sauron} (script, Signaux, D386 (SG4)) Son court par type de signal recu : c35ef2864 test (rouge VU 14:33 : tests 2986/2989) puis ca8fd0fd5 correctif (vert VU 14:39 : tests 2989/2989), branche sauron-signal-son-1315, SAURON-1315 / SAURON-1415. Sons du moteur provisoires, ligne dans Placeholders.txt.

## Journal

Détail daté, le plus récent en dernier.
- ARWEN-1345 (2026-12-10 13:49, essais-1520 HEAD, docs seulement, sans C++) : Signaux H2 et H3 VERIFIES A LA LECTURE, ligne Avancement retiree. H3 (Alt + clic sur la mini-carte) : 79a6c27e5 test rouge, 851188e69 correctif, DANS main (ancetre verifie), Script/UI/HOLGameScreenScript.as:2010-2016 (HOLMinimap::ClickAction avec bAlt -> ServerPostSignal). H2 (mini-carte animee) : Script/UI/HOLSignalMarks.as (Mark : taille = BaseSize x HOLSignalInputRead::PulseScale, meme regle C++ que la marque au sol HOLSelectionMarkers.cpp:970) + HOLSignalMarks_Test.as + HOLSignalPulse_Test.as. D870 : taille / 3 validee par l utilisateur sans nouvel essai. Rien a coder ; geste reel Alt + clic mini-carte non rejoue par cet agent.
- 2026-12-10 relevé suivi / code (relevé complet, étape 7b) : 1 ajoutée (prio:206).
- SAURON-1315 (2026-12-18 13:2x, sauron-libre-1805, sans C++ : chaine ClientReceiveSignal (HOLRpcPlayer.as) -> HOLRpcBridge::ReceiveSignal -> AHOLPlayerController::ReceiveSignal ne joue rien et le son se pose apres, en script). Script/Signals/HOLSignalSound.as : PlanFor(Kind) (onde 1kSineTonePing, hauteur % et volume % par type : Neutre 100/60, Attaque 160/90, Defends 70/80, Besoin d'aide 140/100, Regroupement 115/80, Eclaire 200/50), Play(Kind) appele par ClientReceiveSignal apres le pont ; ligne de journal 'Signal sound: <Nom> (kind N) pitch P % volume V % (<chemin>)'. Test HOLSignalSound_Test.as (4 tests), rouge NON VU (pas de build ni quick_check dans l'agent) : la principale lance quick_check -Parts tests sur le commit c35ef2864 puis ca8fd0fd5. Reste : essai a l'oreille (hauteurs a regler), vrai son par type plus tard.
- SAURON-1415 (2026-12-18 14:39, sauron-signal-son-1315, sans C++) : rouge et vert de SAURON-1315 VUS par quick_check -Parts tests du worktree. ROUGE a c35ef2864 (14:29 a 14:33, 249 s) : tests 2986/2989 FAIL, echecs Signals.HOLSignalSound_Test.Test_SignalSoundEveryValidKindPlays, Test_SignalSoundKindsDiffer, Test_SignalSoundPlayedLine (Test_SignalSoundUnknownKindIsSilent passe sur le bouchon : normal, un bouchon ne joue rien). VERT a ca8fd0fd5 : 2989/2989 PASS deux fois (after_commit de INTEG-1310 14:24 a 14:28, puis ce quick_check 14:33 a 14:39, 332 s), les 4 tests SignalSound verts. Le worktree est revenu sur la branche sauron-signal-son-1315 (HEAD ca8fd0fd5). Reste : fusion de la branche, essai a l oreille par l utilisateur (son non entendu, -nosound), vrais sons par type a la place de l onde du moteur (Placeholders.txt).
