# Roblox MMORPG Learning Project

A comprehensive MMORPG game built with Roblox Studio and Luau, featuring multiple worlds, rank progression, combat systems, and safe zones.

## 🎮 Features

### World System
- **3 Unique Worlds**: Natural, Desert, and Fire themed environments
- **Dynamic Lighting**: Each world has distinct atmospheric settings
- **Portal System**: Seamless teleportation between worlds with cooldown protection

### MMORPG Progression
- **Rank System**: 13 ranks from Newbie to Immortal with XP progression
- **Rebirth System**: Players can rebirth to gain permanent bonuses
- **XP Bar**: Real-time experience tracking with smooth animations

### Combat & Monsters
- **Monster AI**: Intelligent creatures that chase, attack, and patrol
- **Weapon System**: Sword-based combat with damage dealing and cooldowns
- **Visual Effects**: Punch animations, damage popups, and impact effects

### Safe Zone System
- **City-like Structures**: Glowing green towers and platforms
- **Healing Zones**: Automatic HP regeneration while in safe areas
- **Monster Protection**: Monsters cannot attack players in safe zones
- **Spawn Points**: Studded platforms for safe player spawning

### UI & Notifications
- **Player Display**: Rank and rebirth info above player heads
- **XP Notifications**: Popup notifications for XP gains
- **Healing Effects**: Visual feedback for HP regeneration
- **Damage Indicators**: Real-time damage display

## 🛠️ Technical Architecture

### Modular Design
- **WorldMapGenerator**: Handles world creation and theming
- **PortalManager**: Manages inter-world teleportation
- **RankSystem**: Player progression and data management
- **MonsterSystem**: AI and spawning logic
- **WeaponSystem**: Combat mechanics and tool management
- **SafeZoneSystem**: Protection and healing zones
- **PlayerDisplay**: UI management for player information

### Best Practices
- **Separation of Concerns**: Each system handles specific functionality
- **Event-Driven Architecture**: RemoteEvents for client-server communication
- **Error Handling**: Comprehensive validation and debugging
- **Performance Optimization**: Efficient AI updates and cleanup systems


## 🎯 Gameplay Loop

 - **Spawn**: Players start in safe zones with basic weapons
 - **Explore**: Travel between worlds using portals
 - **Combat**: Fight monsters to gain XP and progress ranks
 - **Heal**: Return to safe zones for HP regeneration
 - **Progress**: Level up ranks and unlock rebirth options

## 🔧 Configuration

### Monster Spawning
- Spawn rate: Every 10 seconds per world
- Detection range: 100 studs
- Attack range: 10 studs
- Damage: 10-50 HP per attack

### Safe Zone Healing
- Heal rate: 2 HP per second
- Update interval: 0.5 seconds
- Visual effects: Green healing particles

### XP System
- XP source: Monster kills only
- Rank progression: Exponential scaling
- Rebirth requirements: Max rank achievement
