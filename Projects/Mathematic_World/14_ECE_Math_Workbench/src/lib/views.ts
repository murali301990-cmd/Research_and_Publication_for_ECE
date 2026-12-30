// Folder-to-view routing. The single source of truth for which workspace folders feed which view.
// Every path is relative to Projects/<Active_Project>/ — nothing here ever reaches another project.

export type ViewId = "workbench" | "toc" | "simulations" | "ideas" | "sandbox" | "settings";

export interface ViewDef {
  id: ViewId;
  label: string;
  href: string;
  /** Folders inside Projects/<project>/ that this view reads. */
  folders: string[];
  blurb: string;
}

export const PM_FOLDER = "00_Project_Management";
export const NOTES_FOLDER = "08_Study_and_Important_Notes";
/** Study folders the dashboard reads. PowerSupply uses its own numbering, 05_ instead of 08_. */
export const NOTES_FOLDERS = [NOTES_FOLDER, "05_Study_and_Important_Notes"];
export const SANDBOX_FOLDER = "09_Interactive_Sandboxes";
export const SIM_FOLDER = "02_Simulations_and_Calculations";
export const ECAD_FOLDER = "03_Hardware_Design_ECAD";
export const ARCHIVE_FOLDER = "99_Archive";

export const VIEWS: ViewDef[] = [
  {
    id: "workbench",
    label: "Workbench",
    href: "/workbench",
    folders: ["01_Datasheets_and_References", SIM_FOLDER],
    blurb: "Datasheets, references and calculation files",
  },
  { id: "toc", label: "Project & TOC", href: "/toc", folders: [PM_FOLDER], blurb: "Status, TOC progress and milestones" },
  {
    id: "simulations",
    label: "Simulations & Hardware",
    href: "/simulations",
    // + simulation scripts from 02_ when the project has no ECAD files (e.g. Mathematic_World); see SIM_EXT
    folders: [ECAD_FOLDER],
    blurb: "ECAD schematics/layouts and simulation scripts",
  },
  { id: "ideas", label: "Study Guides", href: "/ideas", folders: NOTES_FOLDERS, blurb: "Finished guides, books and flash cards" },
  { id: "sandbox", label: "Live Sandbox Runner", href: "/sandbox", folders: [SANDBOX_FOLDER], blurb: "Live, auto-reloading sandboxes" },
  {
    id: "settings",
    label: "Settings",
    href: "/settings",
    folders: ["10_AI_Agents_and_Automation", "13_DropX_Tracking_Dashboard", ARCHIVE_FOLDER],
    blurb: "Agent configs, dashboard internals, archive",
  },
];

/** The view shown on first load and after picking a project. */
export const DEFAULT_VIEW: ViewId = "sandbox";

/** Views listed in the sidebar. The others stay in VIEWS (VIEW_FOLDERS below is built from it) and open by URL only. */
export const SIDEBAR_VIEW_IDS: ViewId[] = ["sandbox", "ideas"];

/** Folders that never appear anywhere in the UI (they stay untouched on disk). */
export const HIDDEN_FOLDERS = [
  "04_Manufacturing_Outputs",
  "05_Firmware_and_Embedded",
  "06_Digital_Oscilloscope_CRO",
  "07_Lab_Testing_and_Verification",
  "11_React_Sandboxes",
  "12_Tracking_Dashboard",
];

/** Every folder some view may read: the watcher and the path guard use this list. */
export const VIEW_FOLDERS = [...new Set(VIEWS.flatMap((v) => v.folders).concat(SIM_FOLDER))];

/** Simulation / math script types shown in "Simulations & Hardware" when a project has no ECAD files. */
export const SIM_EXT = new Set([".m", ".mlx", ".slx", ".mdl", ".py", ".ipynb", ".mat", ".asc", ".cir", ".net", ".sp", ".plecs", ".psimsch", ".jl", ".r", ".nb", ".mw", ".ggb"]);

/** Study Guides lists final study material only: 08_/PDF and 08_/HTML (flat). Same rule in every project. */
export const STUDY_PDF_FOLDER = "PDF";
export const STUDY_HTML_FOLDER = "HTML";
export const STUDY_EXT = new Set([".pdf", ".html", ".htm"]);

/** Hidden sub-folders of 08_Study_and_Important_Notes — kept on disk, never shown on the dashboard:
 *  _Tool_Reference = build scripts, figures, sources; _Archive = everything else (md notes, Quick_Ideas.md). */
export const TOOL_REFERENCE_FOLDER = "_Tool_Reference";
export const NOTES_ARCHIVE_FOLDER = "_Archive";

/** Sandbox entry types listed by the Live Sandbox Runner. */
export const SANDBOX_EXT = new Set([".html", ".htm", ".js", ".svg"]);

/** Folders new projects get (only the ones the UI uses). */
export const NEW_PROJECT_FOLDERS = [
  PM_FOLDER,
  "01_Datasheets_and_References",
  SIM_FOLDER,
  ECAD_FOLDER,
  NOTES_FOLDER,
  SANDBOX_FOLDER,
  "10_AI_Agents_and_Automation",
  ARCHIVE_FOLDER,
];

export const viewById = (id: ViewId) => VIEWS.find((v) => v.id === id)!;
export const SIDEBAR_VIEWS = SIDEBAR_VIEW_IDS.map(viewById);
export const DEFAULT_VIEW_HREF = viewById(DEFAULT_VIEW).href;
