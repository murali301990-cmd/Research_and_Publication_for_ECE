import type { Metadata } from "next";
import { EngineeringView } from "./view";

export const metadata: Metadata = { title: "Simulations & Hardware" };

export default function EngineeringPage() {
  return <EngineeringView />;
}
