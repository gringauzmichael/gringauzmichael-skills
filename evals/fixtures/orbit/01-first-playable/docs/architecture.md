# Architecture

## Scenes

A scene is a class with `enter()`, `update(dt)`, `draw(ctx)` and `exit()`. `src/scenes/index.ts` registers every scene by name, and `src/main.ts` starts the loop on `MenuScene`.

- `MenuScene`: title and start prompt.
- `PlayScene`: the game itself.
- `HighScoreScene`: shown when the last life is lost; records the score.

## Events

Scenes talk through the bus in `src/events.ts` and never call each other. Events: `player:hit`, `level:complete`, `game:over`.
