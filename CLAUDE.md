# [Nom du jeu]

## Le jeu
- Genre : [tycoon]
- Pitch : [tycoon aquatique]
- Document de game design : docs/GAME_DESIGN.md

## Organisation
- Scripts synchronisés avec Studio via Script Sync :
  - src/Server  ↔ ServerScriptService.Server
  - src/Shared  ↔ ReplicatedStorage.Shared
  - src/Client  ↔ StarterPlayer.StarterPlayerScripts.Client
- Nommage : `nom.server.luau` = Script serveur, `nom.local.luau` = LocalScript, `nom.luau` = ModuleScript
  - Dans src/Client, utiliser `nom.local.luau` (LocalScript). `nom.client.luau` crée un Script en RunContext Client, qui s'exécute deux fois depuis StarterPlayerScripts.
- La géométrie, les modèles et l'UI vivent dans la place (Team Create), pas dans Git.
- `exports/` : fichiers à uploader sur Roblox (GLB, PNG, WAV, RBXM). Seul dossier autorisé pour les uploads Open Cloud.

## Règles
- Toujours écrire les scripts dans src/ (jamais directement dans Studio) pour qu'ils soient dans Git.
- Le serveur a toujours autorité : ne jamais faire confiance au client (argent, dégâts, achats).
- Les assets des artistes sont dans Workspace.Assets / ReplicatedStorage.Assets : ne pas les modifier sans demander.
- Demander confirmation avant : DataStore, achats Robux, publication, upload d'un asset (permanent) et archivage d'un asset.
- Ne pas supprimer un objet de la scène que je n'ai pas créé (ex. un Decal ajouté par l'équipe) sans demander.
- Code en Luau `--!strict`, commentaires en français.

## Historique
- Le projet est reparti d'une scène vide le 27/11/2026. L'ancien prototype (crevette, requin, poisson voxel, système générique Animaux avec tag + attributs) est conservé dans Git : commit `9b7b673`, branche `sauvegarde/animaux`. S'en inspirer si on refait des créatures, sans le restaurer tel quel sauf demande.
- Pas de plugin Studio d'édition : ne pas en proposer sauf demande.

## Conception
- Les attributs Roblox n'ont pas de type « liste » : un choix parmi des valeurs = string libre, avec les valeurs valides dans un module et un warn en console si la valeur est inconnue.
- Les scripts ne tournent pas en mode Édition : pour un aperçu en Édition, appeler le module concerné via MCP.
- Dans Shared, utiliser des `require(script.Parent.X)` relatifs entre modules.
- Un système par type d'objet (ex. un seul script serveur générique piloté par une config), pas un script par objet.

## Assets et import
- Un asset réutilisable (Asset Manager) doit être créé à partir du modèle **configuré** (tag + attributs), jamais depuis l'import brut du GLB, qui n'a ni tag ni attributs. Méthode : `SerializationService:SerializeInstancesAsync` → `.rbxm` dans `exports/` (vérifier un checksum) → upload Open Cloud `assetType: Model`.
- Import d'un GLB (Blender, 1 m = 1 stud) : le modèle arrive tourné d'environ 180°, non ancré, et le Model et le MeshPart peuvent porter le même nom → chercher le MeshPart par classe (`IsA`), pas par nom.
- Orienter les animaux pour que la tête suive le `LookVector` (−Z) du PrimaryPart.
- Open Cloud ne peut archiver que certains types (Decal…) : les Models et Packages s'archivent à la main dans le Creator Dashboard.

## Pièges connus (scripts)
- Côté client, un tag peut être répliqué avant le `PrimaryPart` du modèle : attendre `GetPropertyChangedSignal("PrimaryPart")` au lieu d'abandonner avec un warn.
- Après chaque changement de script, faire un test de jeu et lire la console (`get_console_output`) avant d'annoncer que c'est fini.

## Outils MCP Roblox Studio
- L'`studio_id` change quand la place est rouverte : en cas d'erreur « not connected », rappeler `list_roblox_studios` une fois, puis prévenir si ça échoue encore.
- `screen_capture` avec position de caméra peut laisser `Workspace.CurrentCamera` en `Scriptable` (le clic droit ne fait plus tourner la caméra). Après une capture, vérifier `CameraType` ; si `Scriptable`, détruire la caméra (Studio en recrée une `Fixed`) en gardant son CFrame.
- Toute modification de la place via MCP passe par `ChangeHistoryService` (annulable avec Ctrl+Z).
- Script Sync ne supprime pas dans Studio les scripts dont le fichier a été supprimé dans src/ : les supprimer aussi dans Studio, puis vérifier que les deux côtés correspondent.
- Un modèle glissé depuis l'Asset Manager peut rester dans `Workspace.Camera` : vérifier aussi ce dossier quand on nettoie la scène.
- `screen_capture` sans position de caméra ne la déplace pas : préférer cette forme quand c'est possible.

## Mise à jour de ce fichier
- Quand une consigne utile pour le projet est donnée dans un prompt (règle, convention, préférence durable), ou qu'un bug ou piège est corrigé et pourrait se reproduire, ajouter une ligne courte dans la section adaptée de ce CLAUDE.md, dans la même tâche, et le mentionner dans le récap.
- Ne pas y mettre ce qui est propre à une seule tâche, ni ce que le code ou Git montre déjà.

## Travail à distance (Remote Control)
Je suis souvent sur un autre ordinateur et je suis la session depuis claude.ai/code : je ne vois pas l'écran du PC.
- Roblox Studio et Blender doivent être ouverts sur ce PC. Si un outil MCP (Roblox_Studio ou Blender) échoue ou ne répond pas, arrête-toi et préviens-moi au lieu de réessayer en boucle.
- Après une modification visuelle (Blender ou la place Studio), fais une capture du viewport et montre-la-moi pour que je puisse valider.
- Préviens-moi (notification) quand une tâche longue est terminée ou quand tu as besoin d'une décision.
- Avant une tâche de plusieurs étapes, annonce ton plan en quelques lignes, puis demande une validation, demande aussi pour les points de la section Règles qui demandent une confirmation.
- À la fin d'une tâche, fais un court récap : fichiers modifiés dans src/, changements faits dans Studio ou Blender, et ce qu'il reste à vérifier à la main.