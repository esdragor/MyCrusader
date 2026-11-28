# Archive Auto_Journey_File.md, nettoyage 0a du 2026-11-28 13:29 (0a-FILE-1329)

Lignes archivees telles quelles (aucune suppression sans archive).

## Ancien en-tete (redite du nettoyage 0a-FILE-1128)
Nettoyage 0a du 2026-11-28 (0a-FILE-1128, main = 052f328) : 28 lignes [x] closes, 14 redites de nettoyages précédents (ancien en-tête compris) et 2 sections périmées (Migration D851, Migration D830/D835) archivées telles quelles dans `Docs\Archive\Auto_Journey_File_archive_2026-11-28.md` ; les nettoyages antérieurs (2026-11-10 au 2026-11-27) y sont rappelés avec leurs archives ; détail `Docs\Rapports\0a-FILE-1128.md`, doutes `Retours\Q-0a-file-1128.md`.

## Lignes [x] closes (sections d origine : Prochaine seance, Arwen, Galadriel)
- [x] (sans C++, scenario) faction_aim_free : FAIT ARWEN-1128b 2026-11-28 10:2x (clics en fractions 0.563 0.633 / 0.966 0.5 / 0.5 0.5, rouge 4874362 vu, vert f1fb532, preflight PASS 56 s, PNG vus ; branche mouse-fraction-1127m) ; reste a rejouer par un humain : Retours\E-faction_aim_free.md
 - [x] (FAIT ARWEN-1128e 2026-11-28 11:2x : TypeName + LockWithReason + panneau + cles po + scenario, rouge dd14602 vu 11:08, preflight PASS 11:26 PNG vus, branche mouse-fraction-1127m, quick_check tests non lance ; reste a rejouer par un humain Retours\E-spec_voie_queue.md) (C++ 3 lignes + script, D934, REGLAGE de l'essai spec_voie_queue) case Frere infirmier GRISEE non cliquable : REGLE FAITE ARWEN-1128d (rouge b2ad2f7 vu 10:48, vert 2464/2464 10:53, HOLCommandGridFace::GetProduceLockFace, branche mouse-fraction-1127m) ; RESTE le crochet : FName TypeName dans FHOLGridCellInfoView (HOLScriptScreen.h:23, rempli depuis ShownGridTypes dans GetGridFrame) puis appel dans HOLCommandGridPanel.as Refresh :197 ; scenario spec_voie_queue a adapter ; Retours\E-spec_voie_queue.md
- [x] (GALADRIEL-1128c 2026-11-28 11:0x, sans C++) quick_check -Parts values vert (commits ab66257, 501e172 sur dawn-honor-sources-1127m ; main a la meme cause, a fusionner) ; question Retours\Q-legions-levee-1128.md (levee 3 s vs 4 s D933).
