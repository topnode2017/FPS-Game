# FPS-Game — Project Documentation

## Overview
A first-person shooter game built for Roblox using the Rojo external toolchain. Features server-authoritative weapon mechanics, NPC targets, round-based gameplay, and a procedurally generated map.

## Toolchain
| Tool | Purpose |
|------|---------|
| **Rojo** | Syncs filesystem to Roblox Studio |
| **Wally** | Package manager |
| **Selene** | Luau linter |
| **StyLua** | Luau formatter |
| **Rokit** | Toolchain manager |

## Controls
| Key | Action |
|-----|--------|
| WASD | Move |
| Left Shift | Sprint |
| C / Left Ctrl | Toggle crouch |
| Mouse1 | Fire |
| Mouse2 | ADS (aim down sights) |
| R | Reload |
| 1 | Assault Rifle |
| 2 | Pistol |
| 3 | Rocket Launcher |
| Scroll Wheel | Zoom in/out (first/third person) |

## Project Structure

```
FPS-Game/
├── default.project.json     # Rojo project config
├── rokit.toml               # Toolchain versions
├── wally.toml               # Package manifest
├── selene.toml              # Linter config
├── .stylua.toml             # Formatter config
├── .gitignore
├── DOCS.md                  # This file
├── game.rbxl                # Built place file
├── Packages/                # Wally packages
├── .claude/
│   └── commands/
│       └── dcp.md           # /dcp slash command
└── src/
    ├── shared/              # ReplicatedStorage.Shared
    ├── server/              # ServerScriptService.Server
    ├── client/              # StarterPlayerScripts.Client
    └── StarterGui/          # StarterGui.Hud
```

## Shared Modules (`src/shared/`)

| Module | Description |
|--------|-------------|
| **Constants.luau** | Game constants: speeds, health, timers, team names, NPC config |
| **Types.luau** | Type definitions: WeaponConfig, PlayerState, HitInfo, RoundState |
| **Enums.luau** | Enums: GamePhase, HitRegion, WeaponSlot |
| **WeaponConfigs.luau** | Stat tables for all 6 weapons |
| **Remotes.luau** | Creates/retrieves RemoteEvents and RemoteFunctions |
| **Util.luau** | Hit region mapping, damage calculation, character-from-part lookup |
| **Spring.luau** | Spring physics class for recoil and sway animations |

## Server Modules (`src/server/`)

| Module | Description |
|--------|-------------|
| **init.server.luau** | Bootstrap — requires and initializes all server systems |
| **GameManager.luau** | Round state machine: Waiting → Warmup → Active → Ended |
| **WeaponServer.luau** | Server-authoritative weapon fire validation, raycast, ammo tracking, projectile handling |
| **DamageHandler.luau** | Applies damage, handles kills, triggers respawn timers |
| **ProjectileManager.luau** | Server-side rocket projectile simulation with AoE explosion |
| **NPCManager.luau** | NPC spawning, R15 rig builder, patrol AI, death/respawn |
| **SpawnManager.luau** | Team assignment, spawn point selection (farthest from enemies) |
| **ScoreManager.luau** | Per-player kills/deaths, team scores, leaderstats |
| **MapManager.luau** | Procedural map: ground, walls, buildings, cover, spawn points |

## Client Modules (`src/client/`)

| Module | Description |
|--------|-------------|
| **init.client.luau** | Bootstrap — requires and initializes all client systems |
| **InputManager.luau** | Keybind handling, state tracking (sprint/crouch/fire/ADS) |
| **PlayerController.luau** | Movement speed modifiers (sprint/crouch/ADS/weapon weight) |
| **CameraController.luau** | Spring recoil, ADS FOV zoom, head bob, mouse sensitivity |
| **WeaponClient.luau** | Client weapon logic: fire, reload, swap, muzzle flash, tracers |
| **ViewmodelManager.luau** | First-person weapon models (Part-based), fire/reload animations |
| **WeaponSounds.luau** | Fire and reload sound effects per weapon |
| **HudController.luau** | Creates ScreenGui, initializes UI, listens to server events |

## UI Components (`src/client/ui/`)

| Component | Description |
|-----------|-------------|
| **HealthBar.luau** | Health bar with color transitions (green → yellow → red) |
| **AmmoCounter.luau** | Magazine and reserve ammo display |
| **Crosshair.luau** | Dynamic crosshair with spread + hit marker |
| **KillFeed.luau** | Kill feed entries with rich text |
| **RoundHud.luau** | Round timer, team scores, phase display |
| **DeathScreen.luau** | Death overlay with respawn countdown |

## Weapons

| Weapon | Type | Damage | RPM | Mag | Range | Special |
|--------|------|--------|-----|-----|-------|---------|
| Assault Rifle | Auto | 25 | 600 | 30 | 500 | — |
| SMG | Auto | 18 | 800 | 25 | 300 | — |
| Shotgun | Semi | 15 | 80 | 6 | 100 | 8 pellets |
| Sniper Rifle | Semi | 90 | 40 | 5 | 1000 | 2x headshot |
| Pistol | Semi | 30 | 300 | 12 | 400 | — |
| Rocket Launcher | Projectile | 100 | 30 | 1 | 500 | AoE explosion (r=20) |

## Architecture

### Weapon Fire Flow (Hitscan)
```
Client: TryFire() → validate ammo/rate → apply spread → fire RemoteEvent
  → play sound, muzzle flash, viewmodel kick, tracer

Server: HandleFire() → validate weapon/ammo/rate/origin → server raycast
  → hit player? → DamageHandler:ApplyDamage()
  → hit NPC? → direct Humanoid damage + kill feed
```

### Weapon Fire Flow (Projectile — Rocket Launcher)
```
Client: TryFire() → fire "FireProjectile" remote → play sound, flash, kick

Server: HandleFireProjectile() → validate → ProjectileManager:FireRocket()
  → creates visible Part in workspace → moves each Heartbeat
  → on hit: Explode() → AoE damage with falloff + LOS check
```

### Round Lifecycle
```
Waiting (need 1+ player) → Warmup (15s) → Active (300s) → Ended (10s) → repeat
```

### NPC System
- R15 rigs built from Parts + WeldConstraints
- Tagged with "NPC" via CollectionService
- Patrol AI: walk to random positions with Humanoid:MoveTo()
- Respawn after 5 seconds on death

## Setup

```bash
# Install toolchain
rokit trust rojo-rbx/rojo lune-org/wally kampfkarren/selene johnnymorganz/stylua
rokit install

# Build
rojo build -o game.rbxl

# Lint
selene src/

# Sync to Studio (live)
rojo serve
```

## Configuration
- `MIN_PLAYERS_TO_START = 1` — solo play enabled
- `NPC_COUNT = 3` — NPCs per round
- `SCORE_TO_WIN = 50` — kills to end round
- `MOUSE_SENSITIVITY = 0.2` — mouse sensitivity (in CameraController)
- Camera zoom: 0.5 (first person) to 20 studs (third person)
