import type { Scene } from "./types";

export class GameOverScene implements Scene {
  enter() {}
  update(_dt: number) {}
  draw(ctx: CanvasRenderingContext2D) {
    ctx.fillText("GAME OVER", 140, 200);
  }
  exit() {}
}
