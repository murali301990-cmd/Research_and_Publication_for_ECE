import { DEFAULT_VIEW_HREF } from "@/lib/views";
import { redirect } from "next/navigation";

export default function Home() {
  redirect(DEFAULT_VIEW_HREF);
}
