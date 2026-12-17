"use client";

import { FileBrowser, ViewTitle } from "@/components/file-browser";

export default function SimulationsPage() {
  return (
    <>
      <ViewTitle
        title="Simulations & Hardware"
        sub="03_Hardware_Design_ECAD — or, for projects without ECAD work, the simulation and math scripts in 02_Simulations_and_Calculations"
      />
      <FileBrowser view="simulations" emptyHint="No ECAD files yet." />
    </>
  );
}
