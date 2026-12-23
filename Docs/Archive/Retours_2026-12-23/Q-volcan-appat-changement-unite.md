# [À RÉPONDRE] Volcan : l'appat de l'IA change d'unite a 27 s (ELROND-0805, prio:64)

Date : 2026-12-23 08:1x. Statut : [À RÉPONDRE]. Code : aucun changement (valeur par defaut = comportement actuel).

## Contexte (cause VUE au journal, volcano_natural, graine 4242, deux rejeux identiques : 02:27 et 08:14)
Sans cavalier dans l'armee de l'IA, `HOLAIVolcano::PlanBait` (Script\AI\HOLAIVolcano.as:136-157) prend, dans l'ordre de l'armee, le PREMIER fantassin dont la fenetre est ouverte
(`Seconds - 15 <= 5 + Travel + 1`, Travel = distance / 700 cm/s) ; un fantassin loin ouvre sa fenetre tot. Journal : `volcano bait: ... sec 34, unit 24` (a 9850 cm), ordre jusqu'a sec 29 ; a sec 28 aucune ligne
(l'unite 20, a 5549 cm, ouvre sa fenetre en MAINTIEN : 28-15 = 13 <= 5 + 7,93 + 1) ; a sec 27 `unit 20` est ordonnee (12 <= 12,93). L'unite 20, d'indice plus bas, prend l'unique place (BaitUnits 1) a l'unite 24, qui
n'est pas rappelee et continue vers (5000, 0). Resultat en jeu : deux fantassins marchent vers la bande, un seul compte comme appat ; les traces (25 s a 15 s) montrent 20 sur la cible a 15 s, 24 a 3500 cm.

## Question : que doit faire l'IA quand une unite plus proche ouvre sa fenetre alors qu'un appat est deja en route ?
- A (defaut, actuel) : rien ; le plus proche remplace l'appat dans le plan, l'ancien continue sa marche (l'evacuation C++ le rappelle s'il entre dans le couloir).
- B : l'appat deja ordonne reste l'appat (le cerveau retient son identifiant) : une seule unite part, jamais deux.
- C : le plus proche de la cible gagne toujours, et l'unite deja en route est rappelee a sa base.
- Autre : a preciser.

## Recommandation
B : c'est ce que dit D1083 Q1 = A (UN soldat). Cout : un champ memoire dans le cerveau (script seul) + un test (rouge d'abord).

## Valeur par defaut codee
A (comportement actuel, aucun code touche).
Reponse (utilisateur, 2026-12-23, REPONSES-1026, réponse globale « tout comme recommandé sauf 7, je recommande de commencer le travail de faire une icone pour chaque et d'avoir le nom et les explications dans le hover de la case et le 12 qui est B ») : B (recommandé). L'appât déjà ordonné reste l'appât (le cerveau retient son identifiant) : une seule unité part, conforme à D1083 Q1. PAS le défaut A : non codé. Décision D1110 (Docs/GDD/Systemes/12_EvenementsMondiaux/Volcan.md) ; tâche Volcan.md prio:64 (appât unique, script seul, HOLAIVolcano.as PlanBait, test rouge d'abord), prio:64 (essai) mise à jour (REPONSES-1026).
