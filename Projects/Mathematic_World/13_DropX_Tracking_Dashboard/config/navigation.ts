import type { NavGroup } from "@/types";
import { Activity, Bot, Cpu, FlaskConical, Gauge, LayoutDashboard, Lightbulb, ListChecks, MonitorPlay } from "lucide-react";

export const navigation: NavGroup[] = [
  {
    label: "3. Views",
    items: [
      { title: "Workbench", href: "/dashboard", icon: LayoutDashboard },
      { title: "Live Sandbox Runner", href: "/dashboard/sandboxes/live", icon: MonitorPlay },
      { title: "Live Changes & Rules", href: "/dashboard/changes", icon: Activity },
      { title: "Quick Idea Capture", href: "/dashboard/ideas", icon: Lightbulb },
      { title: "Workspace Overview", href: "/dashboard/overview", icon: Gauge },
      { title: "Project & TOC (all)", href: "/dashboard/project-toc", icon: ListChecks },
      { title: "Simulations & Hardware", href: "/dashboard/engineering", icon: Cpu },
      { title: "Study & Sandboxes", href: "/dashboard/sandboxes", icon: FlaskConical },
      { title: "AI Agents & Automation", href: "/dashboard/ai-agents", icon: Bot },
    ],
  },
];
