import { WorkspaceProvider } from "@/components/dashboard/workspace-provider";
import { Footer } from "@/components/layout/footer";
import { Header } from "@/components/layout/header";
import { Sidebar } from "@/components/layout/sidebar";
import { SimTelemetryProvider } from "@/components/workbench/sim-telemetry";
import { WorkbenchProvider } from "@/components/workbench/workbench-provider";

export default function AdminLayout({ children }: { children: React.ReactNode }) {
  return (
    <WorkspaceProvider>
      <WorkbenchProvider>
        <SimTelemetryProvider>
          <div className="flex h-screen overflow-hidden">
            <Sidebar />
            <div className="flex flex-1 flex-col overflow-hidden">
              <Header />
              <main className="flex-1 overflow-y-auto p-4 lg:p-6">
                {children}
                <Footer />
              </main>
            </div>
          </div>
        </SimTelemetryProvider>
      </WorkbenchProvider>
    </WorkspaceProvider>
  );
}
