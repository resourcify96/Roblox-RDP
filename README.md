# ECHO (صدى) — Roblox co-op horror prototype

## Scripts
- `src/MapGenerator.server.lua`: dark city, buildings, bell tower, spawn and five bells.
- `src/EchoGameplay.server.lua`: team roles, bell collection, sound pulse events and round timer.
- `src/EchoMonster.server.lua`: articulated blind monster built from Parts and Motor6D joints; listens for sound positions and uses procedural idle/listen/chase/ambush/attack motion.\n- `src/EchoProps.server.lua`: Part-built ancient bells display, radio, stone, whistle, med-kit, lantern and clock-tower gate.

## Install in Roblox Studio
Create four Scripts in ServerScriptService and paste the matching source files. Name them `MapGenerator`, `EchoGameplay`, `EchoMonster`, and `EchoProps`. Keep all enabled and press Play. Run `MapGenerator` first, then `EchoGameplay`, `EchoProps`, and `EchoMonster` (the monster waits for the gameplay signal).

## Honest status
This is an untested prototype. Monster geometry is Part-based, not a high-detail imported mesh. Animation is procedural and requires no animation asset IDs. Audio assets have not been uploaded; do not invent SoundIds. Studio testing, mobile performance checks, multiplayer balancing, and client HUD work remain.
