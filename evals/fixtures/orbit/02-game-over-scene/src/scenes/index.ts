import { MenuScene } from "./MenuScene";
import { PlayScene } from "./PlayScene";
import { GameOverScene } from "./GameOverScene";
import type { Scene } from "./types";

export const scenes: Record<string, () => Scene> = {
  menu: () => new MenuScene(),
  play: () => new PlayScene(),
  gameover: () => new GameOverScene(),
};
