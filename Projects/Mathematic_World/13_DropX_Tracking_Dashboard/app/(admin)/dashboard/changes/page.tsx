import type { Metadata } from "next";
import { ChangesView } from "./view";

export const metadata: Metadata = { title: "Live Changes" };

export default function ChangesPage() {
  return <ChangesView />;
}
