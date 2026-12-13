# ARWEN-1530 (prio:128 spec_voie, prio:131 furtifs demi transparents) : branche furtif-vue-1530 (worktree Arwen)

APPELS_DECLARES: ~45 (arret atteint)
HEURE_DEBUT/HEURE_FIN: 15:28 / 15:56
PREMIER_BUILD: sans C++   BUILD: NON COMPILE (aucun C++ touche)   LAUNCHCHECK_DEBUT: sans C++
TEST_ROUGE: 8a483a67d (Script/Fog/HOLStealthMaterial_Test.as, 3 tests, VU 15:44 : tests 2857/2861 dont les 3 HOLStealthMaterial_Test) ; assertit l'effet : oui (BlendMode reel des 3 assets)   TEST_ROUGE_SEPARE: oui (correctif e349c28ed)
COMMITS: 2 (8a483a67d test, e349c28ed correctif), dernier 15:45, merge_main_fait: non (branche neuve depuis art-placeholders-1330, DLL non verifiee)
TESTS: prio:128 : regen_tables 0 erreur, quick_check -Parts tests 2857/2858 (seul rouge Art.Visual.MigrationKeepsEveryType, voir plus bas) ; prio:131 apres correctif : quick_check -Parts tests apres correctif VU 15:55 : 2860/2861, les 3 HOLStealthMaterial_Test VERTS, seul rouge Art.Visual.MigrationKeepsEveryType (art-placeholders-1330, corrige dans integ-193) ; TESTS_TAUTOLOGIQUES: 0
ESSAIS: aucun (pas de rendu vu a l'ecran : LOGIQUE SEULEMENT)
QUESTIONS: aucune ; RETRAIT_CAPACITE: aucune
FAIT:
- prio:128 COCHEE (edit_line.ps1, 11_Technologies.md) : tous les tests Specialization / voies verts. Le seul rouge, Art.Visual.MigrationKeepsEveryType (Abomination Mesh = Cylindre, gel vide dans HOLArtMigrationFrozen.inl), vient d'art-placeholders-1330 et est deja corrige dans integ-193 (35cf85591, ligne gelee sur /Engine/BasicShapes/Cylinder.Cylinder). Pas de correctif refait (C++ test, build).
- prio:131 : chaine d'appel 3f : script HOLStealth::OwnUnitOpacity / HOLStealthOpacityApply.as -> UHOLUnitOpacityLibrary::SetStealthOpacity (liaison C++ existante) -> HOLInterpolatedInstancesProcessor.cpp donnee 4 (premier .cpp, deja ecrit) -> materiaux. Le manque etait les 3 materiaux M_UnitPlayerColor* en BLEND_Opaque. Correctif sans C++ : Tools/Editor/make_stealth_unit_materials.py (Masked + masque d'opacite tramé par bruit de gradient entrelace sur la donnee 4), 3 .uasset regeneres (editeur, exit 0, 0 erreur). TYPES_A_EXPOSER: aucun.
RESTE:
- prio:131 NON cochee (reste mesure a 2000 unites et vue a l'ecran) ; fusion de furtif-vue-1530 par l'agent de fusion.
- mesure avant/apres a 2000 unites (non faite), vue a l'ecran (non faite), D887 C (teinte) seulement si A gene.
- make_skinned_mannequin.py / make_peasant_mesh.py recreent les materiaux en Opaque : relancer make_stealth_unit_materials.py apres eux (ou le fusionner dans ces scripts).
NON VERIFIE: rendu a l'ecran, cout GPU Masked a 2000 unites, compile du .uasset dans une partie reelle (cook), tests apres correctif.
PROCESSUS_DETACHES: quick_check de fond termine 15:55 ; stray_processes.ps1 non lance (arret dur)
ANOMALIES_PROCESSUS: quick_check a attendu l'editeur (2 editeurs au plus), >10 min ; Test d'editeur Specialization ensure "destroyed while still initialized" vu dans le log (preexistant, non analyse)
GIT_STATUS_PRINCIPALE: docs seulement (11_Technologies.md, Auto_Journey_File.md regenere, ce rapport) : oui
