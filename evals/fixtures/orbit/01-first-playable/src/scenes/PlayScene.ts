import { bus } from "../events";
import { MAX_LIVES } from "../config";
import type { Scene } from "./types";

export class PlayScene implements Scene {
  lives = MAX_LIVES;
  level = 1;
  enter() {
    this.lives = MAX_LIVES;
  }
  update(_dt: number) {}
  hit() {
    this.lives -= 1;
    bus.emit("player:hit", { lives: this.lives });
    if (this.lives === 0) bus.emit("game:over", { level: this.level });
  }
  completeLevel() {
    bus.emit("level:complete", { level: this.level });
    this.level += 1;
  }
  draw(ctx: CanvasRenderingContext2D) {
    ctx.fillText(`lives ${this.lives}`, 10, 20);
  }
  exit() {}
}
