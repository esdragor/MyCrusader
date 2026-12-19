# Relevé suivi / code (étape de clôture 7b, demande de l'utilisateur du 2026-12-10)

Énoncé à donner tel quel aux agents du relevé (lecture seule). Un agent par groupe de documents (au plus 7) ; la session
principale applique seule les propositions vérifiées, en une passe, par `Tools\AutoJourney\edit_line.ps1`, puis
`make_tracking.ps1`. Les agents n'écrivent rien : pas d'édition concurrente, pas de make_tracking en parallèle.

Choix des documents (GLORFINDEL-1801, prio:16 « coûts en tokens » partie 2) : le relevé ne relit PAS tous les documents
touchés par la séance (585 k tokens mesurés), seulement ceux qui ont gagné des lignes `- [x] {prio:` depuis le commit du
début (une tâche cochée est une affirmation à vérifier contre le code). Un seul appel, sans agent :
`powershell -ExecutionPolicy Bypass -File C:\Users\baudo\Documents\MyCrusader\Tools\AutoJourney\releve_docs.ps1 -Since <commit du début> -Groups 7`
rend `<document> : <N> (prio:...)`, `TOTAL`, puis les lignes `GROUPE k : <doc>, <doc>` à coller dans « TA LISTE » (un agent
par ligne GROUPE) ; `RIEN` = aucun agent à lancer, le relevé 7b est fait sans coût. Ce choix remplace l'agent de
vérification du chef : le relevé complet reste possible sur demande de l'utilisateur. Test : `releve_docs_test.ps1`.

Piège d'encodage (2026-12-10) : un script .ps1 écrit en UTF-8 SANS BOM est lu en ANSI par Windows PowerShell 5.1 et
écrit des accents cassés (« Ã© ») dans les docs. Passer les lignes accentuées par un .ps1 avec BOM, ou appeler
`edit_line.ps1` depuis bash, puis vérifier : `grep -c "Ã" <fichiers touchés>` doit rendre 0.

---

BRIEF (audit suivi vs code, LECTURE SEULE)

Projet : jeu RTS Unreal + Angelscript, racine C:\Users\baudo\Documents\MyCrusader (code : Script\**\*.as,
Source\HeroesOfLiberty\**\*.cpp/.h, données Tools\Data\*.csv, Config\*.ini, outils Tools\**\*.ps1/.py). Chaque document de
sujet .md a des décisions `**Dnnn**` (règles voulues par l'utilisateur), une section `## Avancement` et une section
`## Tâches` avec des lignes `- [ ] {prio:N wt:Nom} (étiquettes) texte` ([ ] ouvert, [~] en cours, [x] fait).

But : pour CHAQUE document de ta liste, trouver :
(A) PERIMEE : une ligne de tâche ouverte ([ ] ou [~]) dont l'affirmation est contredite par le code actuel de la copie
principale (ex. « X n'existe pas » alors que X existe ; « à faire » alors que c'est fait et testé). Preuve obligatoire :
fichier:ligne lu. Si seulement une partie est faite : PARTIELLE (proposer la ligne réécrite avec ce qui reste).
(B) MANQUE : une décision Dnnn (ou un point numéroté d'une décision) qui demande quelque chose au jeu, qui N'EST PAS dans
le code, ET qu'aucune ligne de tâche ouverte ne suit (chercher aussi dans les autres documents :
grep -rn "Dnnn" Docs/GDD Docs/Sujets). Preuve d'absence : les recherches faites et leur résultat. Ignorer les décisions
purement documentaires, les choix « écartés », les décisions déjà marquées faites/dans main et vérifiées, les questions
encore ouvertes, ce qui est « hors prototype » et les leçons proposées non adoptées.
Ne pas relever le style, les vieilles notes du Journal ni l'Avancement.

Règles : NE MODIFIER AUCUN FICHIER (pas d'edit_line, pas de git). Ni build, ni tests, ni scripts. grep/rg et lecture
seulement. N'affirmer une absence qu'après plusieurs recherches (nom anglais du type/cvar/fonction, nom français, numéro
de décision dans les commentaires du code). En cas de doute : DOUTE avec la raison, pas MANQUE.

Format de réponse (en français, concis, rien d'autre), une entrée par trouvaille :
```
### <chemin du document relatif à la racine>
- TYPE: PERIMEE | PARTIELLE | MANQUE | DOUTE
  MATCH: <texte littéral unique de la ligne existante, ex. "{prio:117 wt:libre}" ; vide pour MANQUE>
  LIGNE: <ligne complète proposée, une seule ligne. PERIMEE : "- [x] {prio:N wt:X} (PERIMEE, verifie <date> : <preuve courte>) <texte d'origine abrégé>". PARTIELLE : "- [ ] {prio:N wt:X} (<étiquettes> ; relu <date>) <ce qui reste>". MANQUE : "- [ ] {prio:N wt:libre} (<script/données/C++>, <sujet>, Dnnn ; relevé du <date>, aucune ligne avant) <ce qu'il faut faire, effet en jeu>. Test rouge d abord." ; prio proche des tâches voisines du même sujet>
  PREUVE: <fichier:ligne / recherches>
```
Terminer par « RIEN » pour les documents sans trouvaille, et le total. Pas de prose en plus.

TA LISTE : <documents du groupe>
