import type { Metadata } from "next";
import { IdeasView } from "./view";

export const metadata: Metadata = { title: "Idea Capture" };

export default function IdeasPage() {
  return <IdeasView />;
}
