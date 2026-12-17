import type { Metadata } from "next";
import { SandboxRunner, type Selection } from "@/components/sandbox/runner";

export const metadata: Metadata = { title: "Live Sandbox Runner" };

export default async function LiveSandboxPage({ searchParams }: { searchParams: Promise<{ path?: string; sim?: string }> }) {
  const sp = await searchParams;
  const initial: Selection | null = sp.path ? { kind: "html", path: sp.path } : sp.sim ? { kind: "sim", id: sp.sim } : null;
  return (
    <div className="space-y-3">
      <div>
        <h1 className="text-lg font-semibold">Live Sandbox Runner</h1>
        <p className="text-xs text-muted-foreground">
          Every HTML sandbox in a NN_Interactive_Sandboxes folder, plus native React/Canvas simulations, running live and offline. Saving a sandbox reloads it here.
        </p>
      </div>
      <SandboxRunner key={sp.path ?? sp.sim ?? "default"} initial={initial} />
    </div>
  );
}
