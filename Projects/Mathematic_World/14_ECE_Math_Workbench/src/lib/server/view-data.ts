import type { FolderGroup } from "@/lib/types";
import { ARCHIVE_FOLDER, ECAD_FOLDER, NOTES_FOLDER, SANDBOX_EXT, SANDBOX_FOLDER, SIM_EXT, SIM_FOLDER, NOTES_ARCHIVE_FOLDER, STUDY_EXT, TOOL_REFERENCE_FOLDER, VIEWS, type ViewId } from "@/lib/views";
import { listFolder } from "./files";

export const isViewId = (v: string | null): v is ViewId => !!v && VIEWS.some((x) => x.id === v);

/** Folder groups for one view of one project. Only that project's folders are ever read. */
export async function viewGroups(project: string, view: ViewId, opts: { archive?: boolean } = {}): Promise<FolderGroup[]> {
  switch (view) {
    case "simulations": {
      const ecad = await listFolder(project, ECAD_FOLDER);
      // No ECAD work (e.g. Mathematic_World): show the project's simulation / math scripts instead.
      if (ecad.total > 0) return [ecad];
      const sims = await listFolder(project, SIM_FOLDER, { exts: SIM_EXT });
      return ecad.exists ? [ecad, sims] : [sims];
    }
    case "ideas":
      // Final study material only (08_/PDF, 08_/HTML); _Tool_Reference and _Archive stay hidden.
      return [await listFolder(project, NOTES_FOLDER, { exts: STUDY_EXT, skip: new Set([TOOL_REFERENCE_FOLDER, NOTES_ARCHIVE_FOLDER]) })];
    case "sandbox":
      return [await listFolder(project, SANDBOX_FOLDER, { exts: SANDBOX_EXT, skip: new Set(["vendor", "assets", "lib"]) })];
    case "settings": {
      const folders = VIEWS.find((v) => v.id === "settings")!.folders.filter((f) => opts.archive || f !== ARCHIVE_FOLDER);
      return Promise.all(folders.map((f) => listFolder(project, f)));
    }
    default:
      return Promise.all(VIEWS.find((v) => v.id === view)!.folders.map((f) => listFolder(project, f)));
  }
}

const summaryCache = new Map<string, { at: number; counts: Record<string, number> }>();

/** File counts per view for the sidebar badges (archive excluded), cached briefly per project. */
export async function viewCounts(project: string): Promise<Record<string, number>> {
  const hit = summaryCache.get(project);
  if (hit && Date.now() - hit.at < 10_000) return hit.counts;
  const counts: Record<string, number> = {};
  for (const v of VIEWS) {
    const groups = await viewGroups(project, v.id);
    counts[v.id] = groups.reduce((n, g) => n + g.total, 0);
  }
  summaryCache.set(project, { at: Date.now(), counts });
  return counts;
}

export function invalidateCounts(project: string) {
  summaryCache.delete(project);
}
