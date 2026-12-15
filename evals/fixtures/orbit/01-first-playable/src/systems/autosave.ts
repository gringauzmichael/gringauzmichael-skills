import { bus } from "../events";
import { loadSave, saveGame } from "../save/store";

// Saves progress whenever a level is completed.
export function installAutosave() {
  bus.on("level:complete", (payload) => {
    const { level } = payload as { level: number };
    const save = loadSave() ?? { level: 1, highScores: [] };
    saveGame({ level: level + 1, highScores: save.highScores });
  });
}
