import { SAVE_KEY, SAVE_TTL_DAYS } from "../config";

export interface Save {
  level: number;
  highScores: number[];
  touchedAt: number;
}

const DAY_MS = 24 * 60 * 60 * 1000;

export function loadSave(storage: Storage = localStorage): Save | null {
  const raw = storage.getItem(SAVE_KEY);
  if (!raw) return null;
  const save = JSON.parse(raw) as Save;
  if (Date.now() - save.touchedAt > SAVE_TTL_DAYS * DAY_MS) {
    storage.removeItem(SAVE_KEY);
    return null;
  }
  return save;
}

export function saveGame(save: Omit<Save, "touchedAt">, storage: Storage = localStorage) {
  storage.setItem(SAVE_KEY, JSON.stringify({ ...save, touchedAt: Date.now() }));
}
