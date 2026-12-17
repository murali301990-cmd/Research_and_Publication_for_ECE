"use client";

import { useWorkbench } from "@/components/workbench/workbench-provider";
import { LogoMark } from "@/components/ui/logo";
import { Button } from "@/components/ui";
import { navigation } from "@/config/navigation";
import { cn } from "@/lib/utils";
import { useAppDispatch, useAppSelector } from "@/store/hooks";
import { setSidebarOpen } from "@/store/slices/sidebar-slice";
import { FolderClosed, FolderOpen, Plus, X } from "lucide-react";
import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { useEffect, useRef, useState } from "react";

function NewProjectDialog({ onClose }: { onClose: () => void }) {
  const { addProject } = useWorkbench();
  const [name, setName] = useState("");
  const [error, setError] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);
  const input = useRef<HTMLInputElement>(null);
  useEffect(() => {
    input.current?.focus();
    const onKey = (e: KeyboardEvent) => e.key === "Escape" && onClose();
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, [onClose]);
  const preview = name.trim().split(/\s+/).join("_");
  return (
    <div role="dialog" aria-modal="true" aria-label="New project" className="fixed inset-0 z-[70] flex items-center justify-center bg-black/50 p-4" onClick={onClose}>
      <form
        className="w-full max-w-md space-y-4 rounded-xl border border-border bg-card p-5 shadow-dropdown"
        onClick={(e) => e.stopPropagation()}
        onSubmit={async (e) => {
          e.preventDefault();
          setBusy(true);
          const err = await addProject(name);
          setBusy(false);
          if (err) setError(err);
          else onClose();
        }}
      >
        <div>
          <h2 className="text-base font-semibold">New project</h2>
          <p className="mt-1 text-xs text-muted-foreground">
            Creates <code>Projects/{preview || "<name>"}/01–99</code> and adds a RevA entry with a starter chapter to <code>EE_Projects_TOC.json</code>.
          </p>
        </div>
        <input
          ref={input}
          value={name}
          onChange={(e) => {
            setName(e.target.value);
            setError(null);
          }}
          placeholder="e.g. 1kW LLC Resonant Converter"
          aria-label="Project name"
          className="h-10 w-full rounded-lg border border-input bg-transparent px-3 text-sm"
        />
        {error && <p className="text-xs text-destructive" role="alert">{error}</p>}
        <div className="flex justify-end gap-2">
          <Button type="button" variant="outline" size="sm" onClick={onClose}>Cancel</Button>
          <Button type="submit" size="sm" disabled={busy || preview.length < 2}>{busy ? "Creating…" : "Create project"}</Button>
        </div>
      </form>
    </div>
  );
}

function SectionTitle({ children, action }: { children: React.ReactNode; action?: React.ReactNode }) {
  return (
    <div className="mb-1.5 flex items-center justify-between px-2">
      <p className="text-2xs font-semibold uppercase tracking-widest text-muted-foreground">{children}</p>
      {action}
    </div>
  );
}

export function Sidebar() {
  const { isOpen, isCollapsed } = useAppSelector((state) => state.sidebar);
  const dispatch = useAppDispatch();
  const closeMobile = () => dispatch(setSidebarOpen(false));
  const pathname = usePathname();
  const router = useRouter();
  const { projects, projectsError, project, folders, totalFiles, folder, setProject, setFolder } = useWorkbench();
  const [creating, setCreating] = useState(false);

  const goWorkbench = () => {
    closeMobile();
    if (pathname !== "/dashboard") router.push("/dashboard");
  };

  return (
    <>
      {isOpen && <div className="fixed inset-0 z-40 bg-black/40 lg:hidden" onClick={closeMobile} aria-hidden="true" />}

      <aside
        className={cn(
          "fixed inset-y-0 left-0 z-50 flex flex-col border-r border-sidebar-border bg-sidebar transition-all duration-200",
          "lg:relative lg:z-auto",
          isCollapsed ? "w-[64px]" : "w-[272px]",
          isOpen ? "translate-x-0" : "-translate-x-full lg:translate-x-0",
        )}
      >
        <div className="flex h-[60px] items-center justify-between border-b border-sidebar-border px-4">
          <Link href="/dashboard" aria-label="Workbench home" onClick={closeMobile} className={cn(isCollapsed && "mx-auto")}>
            <LogoMark showWordmark={!isCollapsed} />
          </Link>
          <button onClick={closeMobile} className="rounded-md p-1 text-muted-foreground hover:text-foreground lg:hidden" aria-label="Close sidebar">
            <X className="h-4 w-4" />
          </button>
        </div>

        <nav className="flex-1 space-y-5 overflow-y-auto px-2.5 py-4" aria-label="Workbench navigation">
          {!isCollapsed && (
            <section aria-label="Select project">
              <SectionTitle
                action={
                  <button onClick={() => setCreating(true)} className="inline-flex items-center gap-0.5 rounded-md px-1.5 py-0.5 text-2xs font-semibold text-primary hover:bg-primary/10">
                    <Plus className="h-3 w-3" /> New
                  </button>
                }
              >
                1. Select project
              </SectionTitle>
              {projectsError && <p className="px-2 text-xs text-destructive">{projectsError}</p>}
              <ul className="space-y-0.5">
                {projects.map((p) => {
                  const active = project?.id === p.id;
                  return (
                    <li key={p.id}>
                      <button
                        onClick={() => {
                          setProject(p.id);
                          goWorkbench();
                        }}
                        aria-current={active ? "true" : undefined}
                        title={p.hasFolder ? p.name : `${p.name} (no Projects/${p.name} folder yet)`}
                        className={cn(
                          "flex w-full items-center gap-2 rounded-md px-2 py-1.5 text-left text-[13px] transition-colors",
                          active ? "bg-primary/10 font-semibold text-primary" : "text-sidebar-foreground hover:bg-sidebar-accent",
                        )}
                      >
                        <span className={cn("min-w-0 flex-1 truncate", !p.hasFolder && "opacity-60")}>{p.name}</span>
                        <span className="shrink-0 rounded bg-success/10 px-1.5 py-px text-2xs font-semibold text-success">{p.rev}</span>
                      </button>
                    </li>
                  );
                })}
              </ul>
            </section>
          )}

          <section aria-label="Workspace folders">
            {!isCollapsed && (
              <SectionTitle action={<span className="rounded-full bg-muted px-1.5 py-px text-2xs font-semibold text-muted-foreground">{totalFiles.toLocaleString()} files</span>}>
                2. Workspace folders
              </SectionTitle>
            )}
            <ul className="space-y-0.5">
              {folders.map((f) => {
                const active = folder === f.name && pathname === "/dashboard";
                const Icon = active ? FolderOpen : FolderClosed;
                return (
                  <li key={f.name}>
                    <button
                      onClick={() => {
                        setFolder(f.name);
                        goWorkbench();
                      }}
                      title={`${f.base}${f.exists ? "" : " (not created yet)"}`}
                      aria-current={active ? "true" : undefined}
                      className={cn(
                        "flex w-full items-center gap-2 rounded-md px-2 py-1.5 text-left text-xs transition-colors",
                        active ? "bg-primary/10 font-semibold text-primary" : "text-sidebar-foreground hover:bg-sidebar-accent",
                        !f.exists && "opacity-50",
                        isCollapsed && "justify-center px-0",
                      )}
                    >
                      {isCollapsed ? (
                        <span className="font-mono text-[11px]">{f.name.slice(0, 2)}</span>
                      ) : (
                        <>
                          <Icon className="h-3.5 w-3.5 shrink-0" />
                          <span className="min-w-0 flex-1 truncate">{f.name}</span>
                          {f.shared && <span className="text-2xs text-muted-foreground">shared</span>}
                          <span className={cn("shrink-0 rounded px-1.5 py-px text-2xs tabular-nums", f.files ? "bg-primary/10 text-primary" : "bg-muted text-muted-foreground")}>{f.files}</span>
                        </>
                      )}
                    </button>
                  </li>
                );
              })}
            </ul>
          </section>

          {navigation.map((group) => (
            <section key={group.label} aria-label={group.label}>
              {!isCollapsed && <SectionTitle>{group.label}</SectionTitle>}
              <ul className="space-y-0.5">
                {group.items.map((item) => {
                  const active = pathname === item.href;
                  const Icon = item.icon;
                  return (
                    <li key={item.href}>
                      <Link
                        href={item.href}
                        onClick={closeMobile}
                        title={isCollapsed ? item.title : undefined}
                        aria-label={isCollapsed ? item.title : undefined}
                        aria-current={active ? "page" : undefined}
                        className={cn(
                          "flex items-center gap-2.5 rounded-md px-2 py-1.5 text-xs font-medium transition-colors",
                          active ? "bg-primary/10 text-primary" : "text-sidebar-foreground hover:bg-sidebar-accent",
                          isCollapsed && "justify-center px-0",
                        )}
                      >
                        {Icon && <Icon className="h-4 w-4 shrink-0" />}
                        {!isCollapsed && <span className="truncate">{item.title}</span>}
                      </Link>
                    </li>
                  );
                })}
              </ul>
            </section>
          ))}
        </nav>
      </aside>
      {creating && <NewProjectDialog onClose={() => setCreating(false)} />}
    </>
  );
}
