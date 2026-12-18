# [À RÉPONDRE] Fin de croisade : valeurs de l'échec et du succès (prio:21, FARAMIR-1445)

Contexte : le GDD 13.7 (D88 / D138) dit « échec = Désillusion + longue recharge, succès = XP modérée au héros + recharge normale » sans chiffres.
Le code (`Script\Factions\HOLCrusadeOutcome.as`, branche `croisade-fin-1445`) applique des défauts derrière quatre cvars, une ligne à changer chacun.

## Question 1 : combien, pour l'échec ?
Défaut codé : longue recharge 600 s (le double de la normale, 300 s) ; Désillusion = malus Demoralised de la table de moral pendant 120 s
(`hol.Crusade.DisillusionSeconds`), sur les unités du joueur à moins de 6000 cm de son centre principal (`hol.Crusade.DisillusionRadiusCm`).
- A : 600 s de recharge, Désillusion 120 s (défaut). Un échec coûte deux fois le délai en attente : lisible, sans punir à l'excès.
- B : 900 s de recharge (3 fois la normale), Désillusion 180 s : l'échec fait mal, la croisade devient un pari.
- C : 450 s de recharge, Désillusion 60 s : indulgent, on retente vite.
- Autre : à dire.
Recommandation : A. Valeur par défaut codée : A (`hol.Crusade.FailCooldownSeconds` 600, `hol.Crusade.DisillusionSeconds` 120).

## Question 2 : combien d'XP au héros pour un succès ?
Défaut codé : 150 XP (`hol.Crusade.SuccessHeroXP`), soit un duel gagné (D859 n. 9) ; « modérée » = ni un niveau, ni rien.
- A : 150 XP (défaut). - B : 75 XP (moitié d'un duel). - C : 300 XP (le coup d'un héros tué au même niveau). - Autre : à dire.
Recommandation : A. Valeur par défaut codée : A.

## Portes C++ manquantes (TYPES_A_EXPOSER, lot C++ de la séance)
- `UHOLHeroSubsystem::AddXP(Slot, XP, Source)` n'est pas une UFUNCTION (seul `AwardDuelXP`, 150 fixes, l'est) : l'XP du succès n'est que calculée et journalisée.
- `UHOLCrusadeSubsystem::LaunchMain` (ou un `StartMainCooldownForSlot`) n'est pas une UFUNCTION : la longue recharge s'écrit côté client (`PowerCooldownEndMs`, index 7) mais la porte C++ de `CallMainForSlot` reste à 300 s.

Reponse (utilisateur, 2026-12-18 11:5x) : Q1 = A (échec : recharge 600 s, Désillusion 120 s) ; Q2 = « 225 XP » (réponse libre, ni 150 ni 300). Décision D1070 (Docs/GDD/Factions/Templiers/AppelDeCroisade.md).
