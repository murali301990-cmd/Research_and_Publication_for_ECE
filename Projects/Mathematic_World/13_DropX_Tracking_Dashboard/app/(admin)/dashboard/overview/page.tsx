import type { Metadata } from "next";
import { OverviewView } from "./view";

export const metadata: Metadata = { title: "Workspace Overview" };

export default function OverviewPage() {
  return <OverviewView />;
}
