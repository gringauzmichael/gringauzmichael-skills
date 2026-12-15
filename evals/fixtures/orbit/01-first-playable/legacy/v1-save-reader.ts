// The v0.1 save format: a flat object under "orbit-save". Read-only; nothing writes it any more.
export interface V1Save {
  lvl: number;
  scores: number[];
}

export function readV1Save(storage: Storage): V1Save | null {
  const raw = storage.getItem("orbit-save");
  return raw ? (JSON.parse(raw) as V1Save) : null;
}
