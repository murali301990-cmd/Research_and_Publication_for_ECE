import type { FolderGroup } from "@/lib/types";
import { ARCHIVE_FOLDER, ECAD_FOLDER, NOTES_FOLDERS, SANDBOX_EXT, SANDBOX_FOLDER, SIM_EXT, SIM_FOLDER, NOTES_ARCHIVE_FOLDER, STUDY_EXT, TOOL_REFERENCE_FOLDER, VIEWS, type ViewId } from "@/lib/views";
import { countFolder, listFolder } from "./files";

const STUDY_SKIP = new Set([TOOL_REFERENCE_FOLDER, NOTES_ARCHIVE_FOLDER]);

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
    case "ideas": {
      // Final study material only (08_/PDF, 08_/HTML); _Tool_Reference and _Archive stay hidden.
      const groups = await Promise.all(NOTES_FOLDERS.map((f) => listFolder(project, f, { exts: STUDY_EXT, skip: STUDY_SKIP })));
      const found = groups.filter((g) => g.exists);
      return found.length ? found : groups.slice(0, 1);
    }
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
const inFlightCounts = new Map<string, Promise<Record<string, number>>>();

async function countForView(project: string, view: ViewId): Promise<number> {
  switch (view) {
    case "simulations": {
      const ecad = await countFolder(project, ECAD_FOLDER);
      if (ecad > 0) return ecad;
      return countFolder(project, SIM_FOLDER, { exts: SIM_EXT });
    }
    case "ideas": {
      const nums = await Promise.all(NOTES_FOLDERS.map((f) => countFolder(project, f, { exts: STUDY_EXT, skip: STUDY_SKIP })));
      return nums.reduce((a, b) => a + b, 0);
    }
    case "sandbox":
      return countFolder(project, SANDBOX_FOLDER, { exts: SANDBOX_EXT, skip: new Set(["vendor", "assets", "lib"]) });
    case "settings": {
      const folders = VIEWS.find((v) => v.id === "settings")!.folders.filter((f) => f !== ARCHIVE_FOLDER);
      const nums = await Promise.all(folders.map((f) => countFolder(project, f)));
      return nums.reduce((a, b) => a + b, 0);
    }
    default: {
      const folders = VIEWS.find((v) => v.id === view)!.folders;
      const nums = await Promise.all(folders.map((f) => countFolder(project, f)));
      return nums.reduce((a, b) => a + b, 0);
    }
  }
}

/** File counts per view for the sidebar badges (archive excluded), cached per project and computed in parallel. */
export async function viewCounts(project: string): Promise<Record<string, number>> {
  const hit = summaryCache.get(project);
  if (hit && Date.now() - hit.at < 60_000) return hit.counts;
  const inflight = inFlightCounts.get(project);
  if (inflight) return inflight;

  const job = (async () => {
    const entries = await Promise.all(VIEWS.map(async (v) => [v.id, await countForView(project, v.id)] as const));
    const counts = Object.fromEntries(entries);
    summaryCache.set(project, { at: Date.now(), counts });
    inFlightCounts.delete(project);
    return counts;
  })();
  inFlightCounts.set(project, job);
  return job;
}

export function invalidateCounts(project: string) {
  summaryCache.delete(project);
}
