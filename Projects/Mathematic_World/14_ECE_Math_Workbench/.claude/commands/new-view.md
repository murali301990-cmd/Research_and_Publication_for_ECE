---
description: Add a new view without breaking project isolation
argument-hint: <view name> <folders…>
---
Add the view "$ARGUMENTS":

1. Add a `ViewDef` to `VIEWS` in `src/lib/views.ts` (id, label, href, folders, blurb) and an icon in `ICONS` (`src/components/sidebar.tsx`). Folders are names inside `Projects/<p>/` only — never workspace-level paths. Do not use a folder in `HIDDEN_FOLDERS`. To list the view in the sidebar, also add its id to `SIDEBAR_VIEW_IDS`.
2. If the view needs special filtering, add a case to `viewGroups()` in `src/lib/server/view-data.ts`.
3. Create `src/app/(app)/<href>/page.tsx` (client component); use `FileBrowser view="<id>"` or fetch with `useJson(\`/api/…?project=${project}\`, version)`.
4. Any new API route: `requireProject()` first, `resolveInProject()` for paths, `assertWrite()` for POST.
5. Update the tables in `CLAUDE.md` and `docs/FOLDER_VIEW_MAP.md`.
6. Run `/verify` and `/check-isolation`.
