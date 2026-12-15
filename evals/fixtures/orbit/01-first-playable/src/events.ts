export type GameEvent = "player:hit" | "level:complete" | "game:over";

type Listener = (payload?: unknown) => void;
const listeners = new Map<GameEvent, Listener[]>();

export const bus = {
  on(event: GameEvent, fn: Listener) {
    listeners.set(event, [...(listeners.get(event) ?? []), fn]);
  },
  emit(event: GameEvent, payload?: unknown) {
    for (const fn of listeners.get(event) ?? []) fn(payload);
  },
};
