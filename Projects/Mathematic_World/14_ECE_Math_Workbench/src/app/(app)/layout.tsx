import { PageFrame } from "@/components/header";
import { ProjectProvider } from "@/components/project-provider";
import { Sidebar } from "@/components/sidebar";

export default function AppLayout({ children }: { children: React.ReactNode }) {
  return (
    <ProjectProvider>
      <div className="flex h-screen overflow-hidden">
        <Sidebar />
        <PageFrame>{children}</PageFrame>
      </div>
    </ProjectProvider>
  );
}
