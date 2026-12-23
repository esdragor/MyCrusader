# SAURON-1726 (voies-cpp-1455, sujet Docs/GDD/Systemes/11_Technologies.md)

Scripts : aucun script modifié (scripts compiled par le build de after_commit, tests Angelscript verts). Tâche 2 NON FAITE (voir CAUSE).

APPELS_DECLARES: ~45 (arrêt par budget d'appels ; heure 18:02 non atteinte)
HEURE_DEBUT/HEURE_FIN: 17:34:38 / 17:52
PREMIER_BUILD: 17:34 (after_commit, build à jour 3 s)   BUILD: PASS (3 s puis 56 s)   LAUNCHCHECK_DEBUT: non lancé (le premier appel était after_commit, pas de merge main)
TEST_ROUGE: HEAD 46961fb9, rouge VU 17:38 : tests 2614/2615, `HeroesOfLiberty.SpecEffects.RuleGetsTheBlowInputs` (Saved_Tests\Logs\quick_tests.log:42228-42233) ; assertit l'effet : oui   TEST_ROUGE_SEPARE: oui (le rouge est le tip lui-même, le correctif est le commit b7a8993c)
COMMITS: 1 (b7a8993c, 17:42), merge_main_fait: non (46961fb9 est déjà un merge de main)
TESTS: after_commit 17:34 : FAIL 2614/2615 ; after_commit 17:51 (après b7a8993c) : PASS 2615/2615 ; `FirstBlowRaisedByTheLaneRule` VERT aux deux runs ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: aucun
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT:
- Tâche 1 : HEAD de voies-cpp-1455 n'est PAS vert. Cause vue au journal : le 1er appel de la règle est `AttackerSlot 0 / AttackerType ManAtArms / TargetType Spearman` (la victime, mise à 100000 PV, frappe aussi) ; le 2e appel est le premier coup du Lancier (bFirstBlow vrai). Le test supposait `Calls[0]` = Lancier. Le combat est correct, l'hypothèse du test était fausse.
- Correctif (b7a8993c, HOLSpecEffectsCombatTests.cpp) : les appels du Lancier sont choisis par `AttackerSlot == 1`, mêmes assertions ensuite (slot, types, bFirstBlow, 2e coup non premier). Aucune assertion retirée ni assouplie.
- AFTER_COMMIT: PASS build 56 s, tests 2615/2615
RESTE:
- Tâche 2 : CAUSE: non vue. Aucune instrumentation livrée (budget d'appels consommé par l'attente du build/tests). Indice seul, non preuve : `Script/Binds.Cache` ne contient aucune occurrence de UHOLSpecEffectsLibrary / BindDamageRule / FHOLSpecDamageInputs (cache possiblement périmé).
- Prochain pas : UE_LOG dans `BindDamageRule` (HOLSpecEffectsLibrary.cpp:19), un sous-système monde script (modèle UHOLDawnHealHonorInstaller) qui lie `FHOLSpecDamageRule` par `BindUFunction(this, n"DamageRule")` et logge l'appel ; lire la ligne ; puis test rouge et correctif. `DamageRule` compose OpenRanksCharge / SergeantAntiCavalry / SecondWave / SquadronCharge ; à borner par `AttackerType` (SergeantAntiCavalry ne doit pas s'appliquer à tout attaquant) : question de design possible (Q-<nom>).
NON VÉRIFIÉ: rouge 206d369 (retrait du crochet de 11:27) non rejoué ; liaison script -> BindDamageRule jamais exécutée ; effets sous hol.Spec.Effects.Enabled = 1 en partie réelle.
PROCESSUS_DETACHES: aucun processus détaché pour C:\Users\baudo\Documents\HeroesOfLiberty-Sauron
ANOMALIES_PROCESSUS: 1er lancement d'after_commit en arrière-plan (j'ai ensuite attendu par lectures de journal, coûteuses en appels) ; une commande python en heredoc a bloqué 120 s (arrêtée) ; plusieurs UnrealEditor d'autres sessions actifs pendant les builds, non touchés.
GIT_STATUS_PRINCIPALE: `R Retours/Q-ecarts-docs-1201.md -> Docs/Archive/...`, ` M Docs/Domaines_pris.md`, ` M Docs/GDD/Systemes/11_Technologies.md` (ma ligne de journal), ` M Placeholders.txt` (pas par moi) : inchangée hors docs voulus : oui pour mes fichiers
