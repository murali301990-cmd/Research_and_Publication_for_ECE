import type { Metadata } from "next";
import { AgentsView } from "./view";

export const metadata: Metadata = { title: "AI Agents & Automation" };

export default function AgentsPage() {
  return <AgentsView />;
}
