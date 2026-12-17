"use client";

import { FileBrowser, ViewTitle } from "@/components/file-browser";

export default function WorkbenchPage() {
  return (
    <>
      <ViewTitle title="Workbench" sub="01_Datasheets_and_References + 02_Simulations_and_Calculations of the active project" />
      <FileBrowser view="workbench" />
    </>
  );
}
