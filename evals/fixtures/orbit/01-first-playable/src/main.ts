import { scenes } from "./scenes";
import { installAutosave } from "./systems/autosave";
import { migrateV1Save } from "./save/migrate-save";

migrateV1Save();
installAutosave();

const ctx = (document.getElementById("game") as HTMLCanvasElement).getContext("2d")!;
let current = scenes.menu();
current.enter();

let last = performance.now();
function frame(now: number) {
  current.update((now - last) / 1000);
  last = now;
  ctx.clearRect(0, 0, 400, 400);
  current.draw(ctx);
  requestAnimationFrame(frame);
}
requestAnimationFrame(frame);
