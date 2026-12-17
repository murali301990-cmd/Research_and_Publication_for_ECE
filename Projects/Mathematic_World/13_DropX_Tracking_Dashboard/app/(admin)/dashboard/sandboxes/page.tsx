import type { Metadata } from "next";
import { SandboxesView } from "./view";

export const metadata: Metadata = { title: "Math Sandboxes" };

export default function SandboxesPage() {
  return <SandboxesView />;
}
