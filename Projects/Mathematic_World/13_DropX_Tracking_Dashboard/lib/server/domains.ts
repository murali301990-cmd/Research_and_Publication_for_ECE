import type { DomainId } from "@/types/workspace";

// Folder numbering differs between projects (e.g. 06 vs 07 for lab work), so match on the name.
const DOMAINS: { id: DomainId; label: string; re: RegExp }[] = [
  { id: "00", label: "Project Management", re: /^Project_Management$/i },
  { id: "01", label: "Datasheets & References", re: /^Datasheets_and_References$/i },
  { id: "02", label: "Simulations & Calculations", re: /^Simulations_and_Calculations$/i },
  { id: "03", label: "Hardware Design (ECAD)", re: /^Hardware_Design_ECAD$/i },
  { id: "04", label: "Manufacturing Outputs", re: /^Manufacturing_Outputs$/i },
  { id: "05", label: "Firmware & Embedded", re: /^Firmware_and_Embedded$/i },
  { id: "06", label: "Lab & Verification", re: /^(Lab_Testing_and_Verification|Digital_Oscilloscope_CRO)$/i },
  { id: "07", label: "Study, Notes & Manuscripts", re: /^Study_and_Important_Notes$/i },
  { id: "08", label: "Interactive Sandboxes", re: /^(Interactive_Sandboxes|React_Sandboxes)$/i },
  { id: "09", label: "AI Agents & Automation", re: /^AI_Agents_and_Automation$/i },
  { id: "99", label: "Archive", re: /^Archive$/i },
];

export const DOMAIN_LABELS: Record<DomainId, string> = {
  ...(Object.fromEntries(DOMAINS.map((d) => [d.id, d.label])) as Record<DomainId, string>),
  xx: "Other",
};

export function domainOf(relPath: string): DomainId {
  for (const seg of relPath.split("/")) {
    const name = seg.replace(/^\d+_/, "");
    const hit = DOMAINS.find((d) => d.re.test(name));
    if (hit) return hit.id;
  }
  return "xx";
}

// A path inside a LOCKED release: 04_Manufacturing_Outputs/Rev<letter>/...
export const LOCKED_RE = /(?:^|\/)\d*_?Manufacturing_Outputs\/Rev[^/]*\//i;
export const isLocked = (relPath: string) => LOCKED_RE.test(relPath);
