import { Header } from "@/components/header";
import { ProjectProvider } from "@/components/project-provider";
import { Sidebar } from "@/components/sidebar";

export default function AppLayout({ children }: { children: React.ReactNode }) {
  return (
    <ProjectProvider>
      <div className="flex h-screen overflow-hidden">
        <Sidebar />
        <div className="flex min-w-0 flex-1 flex-col">
          <Header />
          <main className="min-h-0 flex-1 overflow-y-auto bg-slate-50/40 p-5">{children}</main>
        </div>
      </div>
    </ProjectProvider>
  );
}
