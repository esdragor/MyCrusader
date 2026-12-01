# 14.4 Déconnexion *(D71, D510, D717 à D722)*

[GDD](../../../../GDD.md) > [Victoire, modes et momentum](../14_VictoireModesEtMomentum.md) > Déconnexion

> **Source unique** : ces règles et les nouvelles décisions sur ce sujet s'écrivent ICI (ou dans un sous-document lié) ; les autres documents n'ont qu'un lien.

## Règle

- **Déconnexion *(décision D71)* : fenêtre de reconnexion.** Pendant ~2-3 min, une IA tient la position (défense, économie de base) et le joueur peut revenir et reprendre la main. Ensuite : en **1v1 classé**, défaite ; en **équipe**, l'IA continue la partie jusqu'au bout, pour ne pas laisser les alliés en infériorité. **Au prototype *(D510)*** : perte de connexion vue en 20 s ; ~3 min pour revenir sous le même nom (« Revenir » dans la liste), avec tout ce que l'emplacement a gagné entre-temps ; ensuite, la règle dépend du format *(D718, plus loin)*. Bandeau à tous avec le compte à rebours. **L'IA qui tient la place *(D717 à D722, dossier `DisconnectInProgress.md`)*** : mode « tenir la position » dès l'ouverture de la fenêtre ; à la fin, **défaite si le joueur est seul dans son camp et qu'il n'y a que deux camps** (1v1, 1 contre 2), **sinon l'IA garde le siège avec le cerveau complet Normal** et le joueur peut revenir tant que la partie dure ; la fenêtre se fige pendant une pause.

## Décisions

**D717** (DQ-1, DQ-2 et DQ-5, § 14.4, précise D71, D510 et D421, réponses de l'utilisateur du 2026-11-04) : **l'IA qui tient la place d'un joueur déconnecté.** Elle joue en mode **« tenir la position »** : **économie de base** (Paysans, maisons, camps) et **défense** de la base et des unités, **sans attaque lointaine, sans expansion, sans duel accepté** ; elle prend la place **dès l'ouverture de la fenêtre de reconnexion** ; elle **dépense le stock gardé** (D510) pour l'économie et la défense, **sans plafond** (le joueur retrouve ce que l'IA a bâti). Niveau Normal, vision du siège, mémoire vide à la prise de place. Écartés : cerveau complet pendant la fenêtre, aucune IA pendant la fenêtre, prise de place après un délai ou seulement à la fin, dépense plafonnée ou nulle.

**D718** (DQ-3, DQ-4, DQ-9 et DQ-10, § 14.4, précise D71, D356 et D357, réponses de l'utilisateur du 2026-11-04) : **fin de fenêtre selon le format, retour tardif.** Le jeu n'a aucune notion de partie « classée » ; la règle se lit sur les **camps fixés au lancement** : **défaite** (comme aujourd'hui, motif « déconnecté », effondrement du siège) si le joueur est **seul dans son camp et qu'il n'y a que deux camps en tout** (1v1, **1 contre 2 compris**) ; **sinon** (équipes, chacun pour soi à 3 et plus) **l'IA garde le siège jusqu'au bout** avec le **cerveau complet de niveau Normal** (attaques, expansions, héros, duels) et l'armée, les bâtiments et les technologies du joueur. **Le joueur peut revenir tant que la partie dure** (nom réservé, « Revenir » dans la liste) et **reprend la main à l'IA**. L'**abandon volontaire** (D356) reste une défaite immédiate dans tous les formats. Écartés : option « classée » au salon (viendra avec un vrai classement), défaite dans tous les cas, IA qui continue dès 3 joueurs, IA qui reste en « tenir », retour sans l'IA (spectateur) ou limité à 10 min.

**D719** (DQ-6, § 14.4, précise D510, réponse de l'utilisateur du 2026-11-04) : **le retour rend tout.** Le siège absent garde, comme son stock, ses **technologies acquises et ses recherches** (y compris une recherche qui se termine pendant l'absence) et les rend au retour. **Défaut du retour déjà codé (R7), vérifié dans le code** : les technologies vivent dans l'état du joueur et se perdaient ; correction en première étape de `DisconnectInProgress.md`. Écarté : ressources seules (contredit D510).

**D720** (DQ-7, § 14.4 et § 16.4, précise D513, réponse de l'utilisateur du 2026-11-04) : **pause et fenêtre.** La fenêtre de reconnexion **se fige pendant une pause** (l'absent ne perd rien) ; si le joueur qui a mis la pause se déconnecte, **la pause est levée d'office** et sa pause reste comptée. Écartés : fenêtre qui court, pause laissée jusqu'à la reprise par un autre après 60 s.

**D721** (DQ-8 et DQ-11, § 14.4 et § 16.4, précise D510, réponses de l'utilisateur du 2026-11-04) : **reconnexion.** Le serveur **expulse l'ancienne connexion** d'un nom qui se reconnecte (un redémarrage en moins de 20 s ne finit plus en spectateur) ; risque d'usurpation par un ami de la clé d'accès **accepté** pour le prototype (un jeton par joueur viendra avec les comptes). Le **client** qui perd la connexion **retente seul** le même siège, avec l'écran « Connexion perdue — nouvelle tentative, 2:41 » et un bouton « Annuler » ; « Revenir » reste le chemin après un plantage du jeu. La durée de la fenêtre a **une seule source** : le serveur la donne au gestionnaire. Écartés : refus avec message, statu quo ; menu puis « Revenir » seulement.

**D722** (DQ-12, § 14.4 et § 15, précise D509 et D369, réponse de l'utilisateur du 2026-11-04) : **ce que voient les autres, et la Diplomatie.** Le tableau des joueurs garde le **nom** avec une pastille « connexion perdue » pendant la fenêtre puis « IA » ensuite (**même ligne de statistiques**) ; la défaite par déconnexion a son texte (« Bob a quitté la partie ») ; en mode Diplomatie l'IA remplaçante **ne propose, n'accepte ni ne refuse rien** (propositions en attente jusqu'au retour). Écartés : IA ordinaire en Diplomatie, aucun marqueur. Dossier : `DisconnectInProgress.md` (T0 à T10).

**D732** (§ 14.4 et § 16.4, précise D717 à D722 et D513, réponse de l'utilisateur du 2026-11-05 soir) : **l'IA qui tient la position d'un siège absent peut produire de la cavalerie légère** (la cavalerie lourde non) ; le siège tenu garde le stock et les technologies de l'absent, rendus au retour ; **le même nom qui revient alors que son ancienne connexion est vivante la remplace** (l'ancienne est expulsée, le siège ne repasse pas « absent ») ; à la fin de la fenêtre d'un camp qui a d'autres sièges, l'IA passe en cerveau complet. Dossier : `DisconnectInProgress.md` (T2, T4, T5).

**D510** (Réseau (M6) — Déconnexion au prototype, 2026-10-23, § 14.4) : **La fenêtre de D71 (~3 min, réglable), puis la défaite** comme un abandon (effondrement de V1) (R-Q5 = B, choix de l'utilisateur, conforme à la recommandation) : bandeau à tous « Bob : connexion perdue — 2:41 » puis « Bob : de retour » (*forme neutre, 2026-10-26, choix de l'utilisateur* : le jeu ne connaît pas le genre) ; **retour sous le même nom** dans la fenêtre, par « Revenir » dans la liste : il reprend emplacement, bâtiments, unités, file de production et ressources. *Précisé le 2026-10-24 (M6-Q13)* : **perte de connexion détectée en 20 s** (au lieu de 60). *Précisé le 2026-10-26 (M6-Q16, réponse de l'utilisateur)* : **les gains de l'absent sont gardés** (dépôts de ses Paysans, remboursements, production pendant l'absence) et retrouvés au retour. L'IA qui tient la place en équipe (D71) viendra avec l'IA.

> Note de lecture (découpage des docs, D510) : Parties périmées : « puis la défaite » ne vaut que pour un joueur seul dans son camp quand il n'y a que deux camps (D718) ; l'IA tient la place dès l'ouverture de la fenêtre (D717) ; les technologies et les recherches sont gardées aussi (D719).

## Avancement

- Déconnexion : T0 à T9 faits ; reste T10 (scénarios, dont `disconnect_look` à rejouer), à vérifier

## Tâches

## Journal

Détail daté, le plus récent en dernier.
