import { describe, expect, it } from "vitest";
import { scenes } from "../src/scenes";

describe("scenes", () => {
  it("registers every scene and enters it", () => {
    for (const make of Object.values(scenes)) expect(() => make().enter()).not.toThrow();
  });
});
