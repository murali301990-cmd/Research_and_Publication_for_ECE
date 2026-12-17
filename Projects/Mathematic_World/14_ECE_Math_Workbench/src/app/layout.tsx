import type { Metadata } from "next";
import "katex/dist/katex.min.css";
import "./globals.css";

export const metadata: Metadata = {
  title: { default: "ECE & Math Workbench", template: "%s · ECE & Math Workbench" },
  description: "Offline-first, project-isolated workbench for the Research_and_Publication_for_ECE workspace.",
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en">
      <body className="antialiased">{children}</body>
    </html>
  );
}
