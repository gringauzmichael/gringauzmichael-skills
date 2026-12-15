import { MenuScene } from "./MenuScene";
import { PlayScene } from "./PlayScene";
import { HighScoreScene } from "./HighScoreScene";
import type { Scene } from "./types";

export const scenes: Record<string, () => Scene> = {
  menu: () => new MenuScene(),
  play: () => new PlayScene(),
  highscore: () => new HighScoreScene(),
};
