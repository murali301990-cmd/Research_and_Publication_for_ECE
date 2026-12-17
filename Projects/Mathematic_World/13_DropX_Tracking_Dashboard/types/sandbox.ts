export interface SandboxInfo {
  path: string; // workspace-relative
  name: string;
  project: string; // Projects/<name>, or "Shared" for the root 08_Interactive_Sandboxes
  key?: string; // lesson key such as "1.2"
  mtime: number;
  size: number;
}

/** Messages the injected bridge posts from inside a sandbox iframe. */
export type SandboxMessage =
  | { __wbSandbox: 1; type: "ready" }
  | { __wbSandbox: 1; type: "error"; message: string; source?: string; line?: number; col?: number; stack?: string }
  | { __wbSandbox: 1; type: "blocked"; message: string }
  | { __wbSandbox: 1; type: "console"; level: "log" | "info" | "warn" | "error"; text: string }
  | { __wbSandbox: 1; type: "clock"; paused: boolean; speed: number }
  | { __wbSandbox: 1; type: "telemetry"; values: Record<string, number>; truth?: { label: string; ok: boolean } };
