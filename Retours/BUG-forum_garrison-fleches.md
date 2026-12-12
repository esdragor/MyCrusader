# [BUG OUVERT] BUG-forum_garrison-fleches : le Forum garni de 3 hommes ne tire qu une fleche (attendu 4)

Constate par l utilisateur le 2026-12-12, en jouant E-forum_garrison (scenario forum_garrison). Mots de l utilisateur : "ne tire qu'une fleche alors qu'il y a 3 hommes dedans (ca devrait etre 4 du coup)".
Attendu (regle de l utilisateur) : 1 fleche de base + 1 par occupant ; 3 occupants = 4 fleches par salve. Constate : 1 fleche.
Tache : Docs\GDD\Systemes\06_ConstructionEtBase\GarnisonEtTirDesTours.md, [ ] {prio:1} (bug).
Piste (NON PROUVEE, REPONSES-1322 n a pas lu le code) : HOLCombatProcessor::ReleaseBuildingArrows (HOLCombatProcessor.cpp, volee de fleches des batiments, lit BuildingAttack / GarrisonSlots) ; si le correctif vit dans ce .cpp, c est du C++ (lot C++, brief_commun.md 3f). A prouver par la chaine d appel avant tout code ; test rouge d abord, sur la vraie chaine (effet : nombre de projectiles par salve avec 0, 1 et 3 occupants).
Reponse: (a venir, aucune question de design : la regle est donnee par l utilisateur)