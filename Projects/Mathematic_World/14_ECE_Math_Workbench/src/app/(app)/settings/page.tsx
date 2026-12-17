"use client";

import { FileBrowser, ViewTitle } from "@/components/file-browser";
import { useProject } from "@/components/project-provider";
import { HIDDEN_FOLDERS } from "@/lib/views";
import { useState } from "react";

export default function SettingsPage() {
  const { project } = useProject();
  const [archive, setArchive] = useState(false);
  return (
    <>
      <ViewTitle title="Settings" sub="10_AI_Agents_and_Automation, 13_DropX_Tracking_Dashboard and (optionally) 99_Archive" />
      <div className="mb-4 grid gap-3 md:grid-cols-2">
        <div className="rounded-xl border border-slate-200 bg-white p-4 text-sm">
          <p className="font-semibold text-slate-800">Isolation</p>
          <p className="mt-1 text-slate-600">
            Every view, count and file event is scoped to <code className="rounded bg-slate-100 px-1">Projects/{project ?? "…"}/</code>. Projects come only from
            EE_Projects_TOC.json.
          </p>
        </div>
        <div className="rounded-xl border border-slate-200 bg-white p-4 text-sm">
          <p className="font-semibold text-slate-800">Not shown in the UI</p>
          <p className="mt-1 font-mono text-xs leading-relaxed text-slate-500">{HIDDEN_FOLDERS.join(" · ")}</p>
          <p className="mt-1 text-xs text-slate-500">Left untouched on disk.</p>
        </div>
      </div>
      <label className="mb-4 inline-flex cursor-pointer items-center gap-2 text-sm text-slate-700">
        <input type="checkbox" checked={archive} onChange={(e) => setArchive(e.target.checked)} className="h-4 w-4 accent-indigo-600" />
        Show 99_Archive
      </label>
      <FileBrowser view="settings" archive={archive} />
    </>
  );
}
