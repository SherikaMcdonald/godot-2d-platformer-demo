# Godot 2D Platformer Demo

A polished 2D platformer prototype built in Godot 4. This project demonstrates player movement, jumping, platform collision, coin collection, scoring, lives, enemy behavior, hazards, and level completion logic.

## Purpose

This project was created as a game development portfolio sample. It demonstrates practical Godot development, GDScript programming, 2D gameplay systems, scene organization, collision handling, and portfolio-ready documentation.

## Features

- Player movement and jumping
- Platform-based level layout
- Collectible coin system
- Score tracking
- Lives system
- Enemy patrol behavior
- Hazard collision and respawn logic
- Finish gate with completion requirement
- User interface messages
- Organized scenes, scripts, screenshots, and documentation

## Tools Used

- Godot 4
- GDScript
- CharacterBody2D
- Area2D
- StaticBody2D
- CollisionShape2D
- CanvasLayer

## Project Structure

- scenes/Main.tscn
- scenes/Player.tscn
- scenes/Coin.tscn
- scenes/Enemy.tscn
- scripts/player_controller.gd
- scripts/coin.gd
- scripts/enemy_patrol.gd
- scripts/game_manager.gd
- scripts/hazard.gd
- scripts/finish_gate.gd
- screenshots/gameplay-start.png
- screenshots/coin-collection.png
- screenshots/level-complete.png
- docs/controls.md
- docs/playtest-notes.md

## Gameplay Summary

The player begins on the left side of the level and moves through platforms to collect coins. The score increases when coins are collected. The player must avoid enemies and hazard zones while moving toward the finish gate. Once the required score is reached, the finish gate completes the level.

## Screenshots

![Gameplay Start](screenshots/gameplay-start.png)

![Coin Collection](screenshots/coin-collection.png)

![Level Complete](screenshots/level-complete.png)

## Skills Demonstrated

This project demonstrates basic 2D game architecture, GDScript scripting, reusable scenes, collision detection, player control systems, UI updates, object interaction, and simple level design.

## Future Improvements

- Add animated sprites
- Add sound effects
- Add background music
- Add multiple levels
- Add a pause menu
- Add enemy variations