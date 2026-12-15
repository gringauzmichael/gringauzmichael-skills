import { readV1Save } from "../../legacy/v1-save-reader";
import { saveGame } from "./store";

// Players from v0.1 still have a save under the old key: convert it once on launch.
export function migrateV1Save(storage: Storage = localStorage) {
  const v1 = readV1Save(storage);
  if (!v1) return;
  saveGame({ level: v1.lvl, highScores: v1.scores }, storage);
  storage.removeItem("orbit-save");
}
