# [À RÉPONDRE] Noms en et ja de la technologie « Levée de la garnison » (GarrisonLevy)

Contexte : le GDD (`Docs/GDD/Systemes/11_Technologies/Palier3.md`) ne donne que le nom français ; HALDIR-1120 (prio:334) a codé un défaut dans `Tools/Localization/fill_po.py` et les deux `Game.po` (en, ja). Il ne s'affichera qu'après le lot C++ (LOCTEXT `TechGarrisonLevy` dans `HOLGameNames.cpp::GetTechnologyName`).

Options (en / ja) :
- A (défaut codé) : « Garrison Levy » / « 守備隊の徴集 »
- B : « Garrison Muster » / « 守備隊の召集 »
- C : « Garrison Call-up » / « 守備隊の動員 »
- Autre : donne les deux noms.

Conséquence visible : le nom de la case X du Forum et de son infobulle, en anglais et en japonais (aujourd'hui « Levée de la garnison » en français dans les trois langues).

Recommandation : A (levy = levée de troupes, terme usuel des jeux de stratégie médiévaux).

Changer le défaut = une ligne de `Tools/Localization/fill_po.py` (clé `HOLGameNames,TechGarrisonLevy`) et les deux `msgstr` de `Content/Localization/Game/{en,ja}/Game.po`.
Reponse (utilisateur, 2026-12-22, par l interface de choix, REPONSES-1410) : « A : Garrison Levy (Recommandé) ». Noms de la technologie Levée de la garnison (GarrisonLevy, case X du Forum et son infobulle) : anglais « Garrison Levy », japonais « 守備隊の徴集 » : défaut codé confirmé (`Tools/Localization/fill_po.py`, clé `HOLGameNames,TechGarrisonLevy`, et `Content/Localization/Game/{en,ja}/Game.po`), aucun changement de code ni de Game.po. Décision D1097 (Docs/GDD/Systemes/11_Technologies/Palier3.md) ; prio:335 : la réponse n est plus un reste (REPONSES-1410).
