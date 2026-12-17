import type { Metadata } from "next";
import { TocView } from "./view";

export const metadata: Metadata = { title: "Project & TOC" };

export default function TocPage() {
  return <TocView />;
}
