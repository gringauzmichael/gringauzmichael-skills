import type { Scene } from "./types";

export class MenuScene implements Scene {
  enter() {}
  update(_dt: number) {}
  draw(ctx: CanvasRenderingContext2D) {
    ctx.fillText("ORBIT - press space", 120, 200);
  }
  exit() {}
}
