# Fish a Fish

## Le jeu
- Genre : tycoon aquatique avec invocation (gacha), sur Roblox.
- Pitch : le joueur invoque des animaux marins qui produisent une ressource dans son aquarium. Il revend cette ressource au meilleur cours de la Bourse aux poissons, puis améliore, altère et met en scène ses animaux.
- Piliers : **Gacha** (invoquer), **Tycoon** (produire, même hors ligne), **Aménager** (décorer son aquarium sur une grille, avec bonus de production).
- Plateformes : PC et mobile, priorité égale. Console plus tard.

## Game design
- **Référence unique : le Google Doc « GDD »** : https://docs.google.com/document/d/1Tpyv_eFciO5kFIZOrj7UvYYXBwWeiRliLgNqcJkraQs/edit
  - Les règles du jeu sont dans les sections principales ; **toutes les valeurs chiffrées sont dans l'annexe « Équilibrage »**, à la fin.
  - Le lire avec le connecteur Google Drive. S'il n'est pas accessible, demander à l'utilisateur de coller la section utile ; ne pas travailler de mémoire.
- `docs/GAME_DESIGN.md` dans le dépôt est obsolète (titres seuls) : ne pas s'y fier. Il sera retiré plus tard.
- Tant qu'une règle de jeu n'est pas dans le GDD, **demander plutôt que l'inventer**.

## Équipe et rôles
- Utilisateur : game designer et game programmer. Il valide les plans et merge les branches.
- 3 game artists : ils travaillent directement dans Studio (Team Create) et y placent eux-mêmes modèles, décors, VFX et sons.
- Claude : écrit le code, maquette l'UI, configure les objets (tags, attributs) quand c'est demandé, génère des assets provisoires dans Blender.

## Environnement
- Studio et Blender tournent sur le PC de développement, connectés à Claude Code via le MCP Roblox Studio et le MCP Blender.
- **En début de session**, vérifier que les deux MCP répondent, et dire lesquels sont disponibles.
- Si un MCP ne répond pas : travailler uniquement sur les fichiers de code (`src/`), sans rien supposer de l'état de la scène. Noter au fur et à mesure ce qui devra être vérifié dans Studio ou Blender.
- Quand la connexion est rétablie : vérifier ces changements en conditions réelles (sync des scripts, Play, sortie console) avant de considérer la tâche terminée.

## Travail à distance (Remote Control)
L'utilisateur suit souvent la session depuis un autre ordinateur (claude.ai/code) : il ne voit pas l'écran du PC de dev.
- Si un outil MCP (Roblox Studio ou Blender) échoue ou ne répond pas, s'arrêter et prévenir au lieu de réessayer en boucle.
- Après une modification visuelle (Blender ou la place Studio), faire une capture du viewport et la montrer pour validation.
- Prévenir (notification) quand une tâche longue est terminée ou quand une décision est nécessaire.
- À la fin d'une tâche, faire un court récap : fichiers modifiés dans `src/`, changements faits dans Studio ou Blender, ce qu'il reste à vérifier à la main.

## Façon de travailler
- **Petite tâche** (correctif, réglage, ajout limité à un système existant) : la faire directement, puis résumer ce qui a changé.
- **Nouveau système ou changement d'architecture** : proposer d'abord un plan court (modules, données, échanges client/serveur) et attendre la validation.
- **Tâche en plusieurs étapes** : annoncer le plan en quelques lignes et demander une validation.
- Objectif : **prototype jouable en moins d'un mois**. Aller au plus simple qui marche ; la boucle invoquer → placer → produire → vendre → améliorer passe avant tout le reste.

## Organisation
- Scripts synchronisés avec Studio via **Script Sync** (pas de Rojo pour l'instant) :
  - `src/Server`  ↔ `ServerScriptService.Server`
  - `src/Shared`  ↔ `ReplicatedStorage.Shared`
  - `src/Client`  ↔ `StarterPlayer.StarterPlayerScripts.Client`
- Nommage : `nom.server.luau` = Script serveur, `nom.local.luau` = LocalScript, `nom.luau` = ModuleScript.
  - Dans `src/Client`, utiliser `nom.local.luau` (LocalScript). `nom.client.luau` crée un Script en RunContext Client, qui s'exécute deux fois depuis StarterPlayerScripts.
- La géométrie, les modèles et l'UI vivent dans la place (Team Create), pas dans Git.
- `exports/` : fichiers à uploader sur Roblox (GLB, PNG, WAV, RBXM). Seul dossier autorisé pour les uploads Open Cloud.

## Git
- Une branche par feature (`feature/nom-court`), créée depuis `master`. Claude commit sur cette branche ; l'utilisateur merge lui-même. **Ne jamais commit ni push directement sur `master`.**
- Messages de commit en français, courts et à l'impératif.
- Ne pas mélanger un reformatage StyLua global avec un changement de gameplay dans le même commit.

## Code
- Luau `--!strict`, propre et fonctionnel.
- Un commentaire en français au-dessus de chaque fonction principale (ce qu'elle fait, ses paramètres importants). Pas de commentaire sur chaque ligne évidente.
- Un système par type d'objet (ex. un seul script serveur générique piloté par une config), pas un script par objet.
- **Toutes les valeurs d'équilibrage** (productions, probabilités, prix, durées, bonus) sont dans des **modules de config dans `src/Shared`**, jamais en dur dans la logique. Elles reprennent l'annexe « Équilibrage » du GDD.
- Dans `Shared`, utiliser des `require(script.Parent.X)` relatifs entre modules.
- **Grands nombres** : les montants montent aux milliards, trillions et au-delà.
  - Ne jamais compter sur l'exactitude à l'unité au-delà de 9 × 10^15 (limite des entiers exacts d'un double).
  - Utiliser des `NumberValue` (pas d'`IntValue`, limité à 9,2 × 10^18) ou des données propres pour les montants.
  - Toujours afficher en abrégé, échelle anglaise (K, M, B, T, Qa, Qi, Sx…), via un seul module de formatage.
- Bibliothèques : seulement des bibliothèques communautaires reconnues (ex. ProfileStore, TopbarPlus). **Demander avant d'en ajouter une.**

## Équilibrage
- C'est le premier jeu de l'utilisateur : l'équilibrage se travaille ensemble. **Ne jamais fixer seul des valeurs d'économie.**
- Proposer des valeurs avec leur raisonnement (ex. « ce prix = environ 3 min de production à ce stade »), en expliquant les notions utiles (courbe de progression, sources et sinks, inflation).
- Quand c'est utile, fournir un petit calcul, un tableau ou une simulation (temps pour atteindre chaque palier) pour montrer l'effet d'un changement avant validation.
- Règles déjà décidées :
  - bonus additifs à l'intérieur d'une même catégorie, multiplicatifs entre catégories ; liste fermée de catégories (niveau, altération, décorations, boost boutique, boost Robux, GamePass ×2) ;
  - prix des améliorations sur une courbe fixée à l'avance, jamais calculés à partir de l'argent réel du joueur (exception : le boost de la boutique, dont le prix suit la production) ;
  - la revente moyenne d'un tirage reste toujours sous le prix d'une invocation.

## Qualité
- Outils fixés par **Rokit** dans `rokit.toml` (Selene, StyLua, Lune) ; `rokit install` sur un nouveau PC.
- Avant chaque commit, lancer les trois (tout doit passer) : `stylua --check src tests`, `selene src tests`, `lune run tests/run`.
- **Tests unitaires** pour la logique pure : tirages (raretés, altérations, Bourse), économie, calculs de production, de prix et de gains hors ligne. Garder cette logique dans des modules **sans dépendance à la scène** pour qu'elle soit testable hors de Studio.
  - Un fichier `tests/Shared/X.spec.luau` par module `src/Shared/X.luau`, qui renvoie `{ ["nom du test"] = function() ... end }` et vérifie avec `assert`. Charger le module avec `tests/lib/Loader.luau` (`Loader.load("X")`), qui simule `script.Parent`.
  - `lune run tests/run` sort en 1 si un test échoue, en 2 si aucun test n'est trouvé.
- Les tirages aléatoires passent par un générateur injectable (`Random`), pour des tests reproductibles. Lune n'a pas le global `Random` : les tests injectent leur propre générateur.
- Après une modification de gameplay, la tester en Play via MCP quand Studio est disponible, et lire la sortie console (`get_console_output`) avant d'annoncer que c'est fini.

## UI
- Claude crée une UI au rendu le plus abouti possible, comme un vrai jeu (couleurs, polices, animations, effets) ; les artistes la remplaceront ensuite dans Studio.
- Tutoriel : des flèches vers les points à atteindre et des consignes très courtes, pas de longs textes.
- Le code trouve les éléments par leur nom, jamais par leur position ou leur style. Ne pas renommer ni déplacer un élément d'UI après qu'un artiste l'a habillé sans demander.
- Toute UI doit être utilisable au doigt sur mobile (boutons assez grands, rien sous les contrôles tactiles Roblox) et vérifiée dans l'émulateur mobile de Studio.
- Les VFX et annonces (ex. pics de la Bourse) ne couvrent jamais l'écran ni les contrôles tactiles.

## Règles
- Toujours écrire les scripts dans `src/` (jamais directement dans Studio) pour qu'ils soient dans Git.
- **Le serveur a toujours autorité** : ne jamais faire confiance au client (argent, invocations, tirages, achats, placement, cours de la Bourse, gains hors ligne, récompenses).
- Les dates (récompenses quotidiennes, compteur de temps de jeu) sont calculées côté serveur en UTC, jamais avec l'horloge du joueur.
- Les assets des artistes sont dans `Workspace.Assets` / `ReplicatedStorage.Assets` : ne pas les modifier sans demander.
- Ne pas supprimer un objet de la scène que Claude n'a pas créé (ex. un Decal ajouté par l'équipe) sans demander.
- **Demander confirmation avant** : DataStore, achats Robux, publication, upload d'un asset (permanent) et archivage d'un asset.

## Monétisation et gains hors ligne
- Les deux font partie du prototype.
- Robux : GamePass et Developer Products, toujours vérifiés côté serveur (`MarketplaceService.ProcessReceipt` pour les produits, idempotent : un reçu ne doit jamais être accordé deux fois). Les identifiants de produits sont dans un module de config. Ne pas créer de produit sur Roblox sans confirmation.
- Pas d'invocation payée en Robux (objet aléatoire payant) sans décision explicite.
- Gains hors ligne : calculés côté serveur à la connexion à partir de l'heure de dernière sauvegarde, versés dans le collecteur, avec un plafond de durée défini dans la config.

## Conception
- Les attributs Roblox n'ont pas de type « liste » : un choix parmi des valeurs = string libre, avec les valeurs valides dans un module et un `warn` en console si la valeur est inconnue.
- Les scripts ne tournent pas en mode Édition : pour un aperçu en Édition, appeler le module concerné via MCP.
- Le code ne dépend d'aucun modèle précis : les assets provisoires générés dans Blender seront remplacés par ceux des artistes sans casser le code.

## Assets et import
- Un asset réutilisable (Asset Manager) doit être créé à partir du modèle **configuré** (tag + attributs), jamais depuis l'import brut du GLB, qui n'a ni tag ni attributs. Méthode : `SerializationService:SerializeInstancesAsync` → `.rbxm` dans `exports/` (vérifier un checksum) → upload Open Cloud `assetType: Model`.
- Import d'un GLB (Blender, 1 m = 1 stud) : le modèle arrive tourné d'environ 180°, non ancré, et le Model et le MeshPart peuvent porter le même nom → chercher le MeshPart par classe (`IsA`), pas par nom.
- Orienter les animaux pour que la tête suive le `LookVector` (−Z) du PrimaryPart. Tourner une MeshPart tourne aussi sa géométrie : mettre plutôt une petite partie invisible « Racine » comme PrimaryPart, orientée tête en avant (un modèle Blender tête en +X arrive tête en −X dans Roblox).
- Style voxel. Les assets provisoires doivent être de qualité, avec son et effets visuels.
- Open Cloud ne peut archiver que certains types (Decal…) : les Models et Packages s'archivent à la main dans le Creator Dashboard.

## Pièges connus (scripts)
- Certains emojis et symboles ne s'affichent pas dans les polices Roblox (ex. 🪙 🪸 ➜ ✕) : vérifier en capture, sinon dessiner la forme avec des Frames.
- Dans une BillboardGui, les Frames tournées (`Rotation`) ne s'affichent que si `ClipsDescendants = false`. Les BillboardGui en `AlwaysOnTop` n'apparaissent pas dans `screen_capture`.
- `StreamingEnabled` est actif : côté client, les parties d'une parcelle arrivent après le modèle tagué. Rafraîchir sur `DescendantAdded` / `WaitForChild` au lieu de lire la parcelle une seule fois au démarrage.
- Côté client, un tag peut être répliqué avant le `PrimaryPart` du modèle : attendre `GetPropertyChangedSignal("PrimaryPart")` au lieu d'abandonner avec un `warn`.

## Outils MCP Roblox Studio
- L'`studio_id` change quand la place est rouverte : en cas d'erreur « not connected », rappeler `list_roblox_studios` une fois, puis prévenir si ça échoue encore.
- `screen_capture` avec position de caméra peut laisser `Workspace.CurrentCamera` en `Scriptable` (le clic droit ne fait plus tourner la caméra). Après une capture, vérifier `CameraType` ; si `Scriptable`, détruire la caméra (Studio en recrée une `Fixed`) en gardant son CFrame. Préférer `screen_capture` sans position de caméra quand c'est possible.
- Toute modification de la place via MCP passe par `ChangeHistoryService` (annulable avec Ctrl+Z).
- Script Sync peut ne pas voir les nouveaux fichiers de `src/` : vérifier qu'ils sont arrivés dans Studio ; sinon, demander à l'utilisateur de relancer Script Sync.
- Script Sync ne supprime pas dans Studio les scripts dont le fichier a été supprimé dans `src/` : les supprimer aussi dans Studio, puis vérifier que les deux côtés correspondent.
- `execute_luau` en Play a son propre cache de `require` : il ne voit pas l'état des modules du jeu et ré-exécute leur code (ex. un 2e ProfileStore). Ne pas y `require` un module serveur qui a des effets ; vérifier plutôt côté client (les RemoteEvent gardent en file les envois tant que le client n'écoute pas).
- En test, un ProximityPrompt hors du champ de la caméra reste caché et la touche E ne fait rien : après avoir téléporté le personnage, orienter `CurrentCamera` vers l'objet avant d'appuyer.
- Pour tester avec un profil neuf sans toucher au DataStore : utiliser temporairement `ProfileStore.New(...).Mock` dans `Donnees.luau`, et le retirer avant le commit.
- Sans « Enable Studio Access to API Services », ProfileStore passe en mode simulé en Studio : rien n'est sauvegardé d'une partie à l'autre.
- Un modèle glissé depuis l'Asset Manager peut rester dans `Workspace.Camera` : vérifier aussi ce dossier quand on nettoie la scène.

## Historique
- Le projet est reparti d'une scène vide le 27/11/2026. L'ancien prototype (crevette, requin, poisson voxel, système générique Animaux avec tag + attributs) est conservé dans Git : commit `9b7b673`, branche `sauvegarde/animaux`. S'en inspirer si on refait des créatures, sans le restaurer tel quel sauf demande.
- Pas de plugin Studio d'édition : ne pas en proposer sauf demande.

## Feuille de route
1. ~~Compléter le GDD~~ : fait le 03/12/2026 (règles + annexe « Équilibrage »).
2. ~~Outillage~~ : fait le 03/12/2026 (Rokit, Selene, StyLua, tests Lune).
3. ~~Boucle de base~~ : faite le 03/12/2026 (invocation, placement, production, collecte, vente, améliorations, sauvegarde).
4. Décorations, boutique et boosts, altérations, gains hors ligne, événements, récompenses et tutoriel : faits le 03/12/2026. **Reste : monétisation** (prix Robux à fixer).
5. Après le prototype : fusion des doublons, rebirth, obby, invocations Robux éventuelles.

## Mise à jour de ce fichier
- Quand une consigne utile pour le projet est donnée dans un prompt (règle, convention, préférence durable), ou qu'un bug ou piège est corrigé et pourrait se reproduire, ajouter une ligne courte dans la section adaptée de ce CLAUDE.md, dans la même tâche, et le mentionner dans le récap.
- Ne pas y mettre ce qui est propre à une seule tâche, ni ce que le code ou Git montre déjà, ni les valeurs d'équilibrage (elles sont dans le GDD et la config).