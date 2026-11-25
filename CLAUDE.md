# [Nom du jeu]

## Le jeu
- Genre : [obby / tycoon / simulator / ...]
- Pitch : [une phrase]
- Document de game design : docs/GAME_DESIGN.md

## Organisation
- Scripts synchronisés avec Studio via Script Sync :
  - src/Server  ↔ ServerScriptService.Server
  - src/Shared  ↔ ReplicatedStorage.Shared
  - src/Client  ↔ StarterPlayer.StarterPlayerScripts.Client
- Nommage : `nom.server.luau` = Script serveur, `nom.client.luau` = Script client, `nom.luau` = ModuleScript
- La géométrie, les modèles et l'UI vivent dans la place (Team Create), pas dans Git.

## Règles
- Toujours écrire les scripts dans src/ (jamais directement dans Studio) pour qu'ils soient dans Git.
- Le serveur a toujours autorité : ne jamais faire confiance au client (argent, dégâts, achats).
- Les assets des artistes sont dans Workspace.Assets / ReplicatedStorage.Assets : ne pas les modifier sans demander.
- Demander confirmation avant : DataStore, achats Robux, publication.
- Code en Luau `--!strict`, commentaires en français.