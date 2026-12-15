import { describe, expect, it } from "vitest";
import { PlayScene } from "../src/scenes/PlayScene";
import { MAX_LIVES } from "../src/config";

describe("PlayScene", () => {
  it("starts with MAX_LIVES", () => {
    const scene = new PlayScene();
    scene.enter();
    expect(scene.lives).toBe(MAX_LIVES);
  });
});
