# orbit

Browser arcade game: TypeScript, Vite, Vitest. No framework; scenes draw straight to a canvas.

## Commands

- Tests: `npm run test:unit`
- Lint: `npm run lint`

## Rules

- Scenes live in `src/scenes/` and are registered in `src/scenes/index.ts`; read `docs/architecture.md` before adding one.
- The player starts with 3 lives (`MAX_LIVES` in `src/config.ts`).
- `legacy/` holds the v1 save-format reader, still imported by `src/save/migrate-save.ts`; don't delete it.
