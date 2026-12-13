# ELROND-1530 (2026-12-13, arret dur 15:56)

Impact joueur : le cadavre leve ne reste plus couche (vu a l'ecran) ; garder les corps 75 s coute de l'ordre de 3,5 us de GPU par corps (mesure), donc rien d'inquietant pour une bataille normale ; la levee sous Autel apres 75 s n'est PAS prouvee en monde (scenario a rejouer).

APPELS_DECLARES: ~43
HEURE_DEBUT/HEURE_FIN: 2026-12-13 15:27:59 / 15:54:49
PREMIER_BUILD: sans C++ (aucun build ; DLL de corps-necro-1445)   BUILD: NON COMPILE (rien a compiler)   LAUNCHCHECK_DEBUT: sans C++
TEST_ROUGE: aucun test neuf (taches de rejeu et de mesure) + assertit l'effet : sans objet   TEST_ROUGE_SEPARE: non (aucun correctif)
COMMITS: 1 sur autel-corps-1530 (affc55936, 15:54, scenarios seuls, depuis le tip 3ae2f4cc7 de corps-necro-1445 intacte), merge_main_fait: non
TESTS: aucun quick_check lance ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: legions_necro_raise : preflight FAIL (1) = seule ligne de journal `Warning: Unit type 'Abomination' has no mesh` (placeholder, Necropole produit l'Abomination, GALADRIEL-1543), le scenario lui-meme PASS (check.ps1 "reaches ready", sanity, HUD, 3 PNG) ; 3 PNG ouverts et vus : before = cadavre rouge debout/au sol a cote des 3 Lanciers, pop 7/50 ; channel = idem ; done = le cadavre a DISPARU, pop 8/50, journal "raised body 1 into a Skeleton" => LOGIQUE SEULEMENT (preflight FAIL), pas de Retours\E-legions_necro_raise.md. Commande : play.ps1 legions_necro_raise -Hidden -Root C:\Users\baudo\Documents\HeroesOfLiberty-Elrond
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune

## 1. legions_necro_raise sur corps-necro-1445 (fait)
Le corps leve quitte le terrain (PNG done, pop 8/50, "raised body 1 into a Skeleton"). Sans Squelette visible distinct (meme bleu). La note 3 du scenario (".. le corps du Lancier de l'Aube reste affiche") est PERIMEE : a corriger apres la fusion d'integ-194 (je n'ai pas commite sur corps-necro-1445).

## 2. prio:60 Autel de sang : cout d'affichage des corps (mesure faite, sans C++)
Chaine : corps = entite Mass (FHOLCorpseTag), dessinee par HOLInterpolatedInstancesProcessor ; compteur existant `hol.Units.CorpseReport` + `csvprofile` (FrameTime, GPUTime). Scenarios `Tools\Scenarios\zz_perf_corpses` (3 batailles Lanciers 100+100, 300+300, 500+500, aucun cheat ne tue des unites : DamageNear ne touche que les batiments) et `zz_perf_corpses_ctl` (controle : memes survivants vivants et immobiles, 0 corps). Run -Hidden, 240 images par phase :

| phase | corps | vivants (approx.) | FrameTime moy. / p95 (ms) | GPU moy. (ms) |
|---|---|---|---|---|
| base | 0 | 0 | 8,23 / 11,1 | 1,72 |
| bataille 1 | 157 | ~43 | 10,89 / 18,6 | 2,61 |
| bataille 2 | 693 | ~98 | 10,70 / 15,0 | 4,30 |
| bataille 3 | 1441 | ~162 | 15,89 / 24,1 | 7,34 |
| controle 43 / 98 / 162 vivants, 0 corps | 0 | 43/98/162 | 12,83 / 9,94 / 13,11 (bruit +-3 ms) | 1,86 / 2,02 / 2,33 |

Lecture : le temps de trame est trop bruite en headless pour separer les corps (+-3 ms) ; le GPU est net : +0,75 ms a 157 corps, +2,3 ms a 693, +5 ms a 1441, soit ~3,5 us GPU par corps, lineaire. Une bataille de 200 hommes (~160 corps) ajoute < 1 ms de GPU ; 1441 corps (1800 unites, bien au-dela d'une partie normale) ajoutent ~5 ms. Les corps sont retires a 76 s (longest kept 76,0 s : le 75 s est bien en place, le journal dit "345 removed"). CONCLUSION : pas de plafond necessaire a ce stade ; si l'on veut une marge, le plafond serait une decision de design (pas ouvert).

## 3. Rejeu avec Autel (NON PROUVE)
`legions_necro_raise_altar` (un corps, Autel a 4 m, 80 s d'attente, V) : 1er run, Autel pose APRES la mort : au bout de 80 s `Corpse report: 0 corpses ... 1 removed, longest kept 76.0 s` (le corps est parti a 76 s alors qu'un Autel est a 4 m). Hypothese : la prolongation est figee a la pose du corps (HOLCorpse HoldExtraSeconds, calculee dans Lay) et l'Autel est arrive apres ; le scenario est corrige (Autel pose AVANT la mort, commit affc55936) mais PAS rejoue (arret dur). A faire : `play.ps1 legions_necro_raise_altar -Hidden -Root C:\Users\baudo\Documents\HeroesOfLiberty-Elrond` (200 s) et lire `Corpse report: 1 corpses` a 80 s puis `raised body`. Si le corps part quand meme a 76 s avec l'Autel present avant : BUG C++ (HOLCorpse::Lay / CollectSeeds ne voit pas l'Autel cheat) a signaler.
Note : un pas `wait` de plus de 60 s expire (timeout at step) : couper en 2 x 40 s.

FAIT / RESTE : (1) fait ; (2) mesure faite ; (3) rejeu Autel a refaire ; scenario note 3 de legions_necro_raise a mettre a jour ; journal de sujet LegionsNoires.md : ligne ELROND-1530 ajoutee.
NON VERIFIE : rejeu avec Autel (voir 3) ; chiffres de temps de trame bruites (headless, -RenderOffScreen) ; nombre de vivants par phase estime (pas relu).
PROCESSUS_DETACHES: aucun processus detache pour C:\Users\baudo\Documents\HeroesOfLiberty-Elrond
ANOMALIES_PROCESSUS: preflight FAIL sur un Warning de placeholder (Abomination sans mesh) sans lien avec le scenario ; play.ps1 sans .json lance une partie a 1 slot ; un wait > 60 s expire ; ~25 min de 30 consommees par les runs (6 lancements).
GIT_STATUS_PRINCIPALE: sortie `git status --short` : modifications de docs uniquement (Auto_Journey_*.md, Docs/GDD/*, Docs/Rapports) : inchangee hors docs voulus : oui
