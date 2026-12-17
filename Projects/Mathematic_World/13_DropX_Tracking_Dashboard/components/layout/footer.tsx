import { siteConfig } from "@/config/site";

export function Footer() {
  return (
    <footer className="mt-8 border-t border-border/80 pt-4 text-xs text-muted-foreground">
      {siteConfig.name} v{siteConfig.version} · runs fully offline · built on the dropx-admin template
    </footer>
  );
}
