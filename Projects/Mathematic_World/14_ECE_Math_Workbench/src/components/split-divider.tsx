"use client";

import { clampPanel, PANEL_DEFAULT, PANEL_MAX, PANEL_MIN, panelPref, usePref } from "@/lib/prefs";
import { useRef } from "react";

/**
 * The divider between the math panel (left) and the sandbox. Dragging moves the --panel width of the enclosing
 * .runner directly, once per frame, and saves it on release; React does not render while dragging.
 * Double-click resets it.
 */
export function SplitDivider({ className }: { className?: string }) {
  const width = usePref(panelPref);
  const drag = useRef<{ runner: HTMLElement; x: number; w: number; next: number; raf: number } | null>(null);
  const finish = () => {
    const d = drag.current;
    if (!d) return;
    drag.current = null;
    cancelAnimationFrame(d.raf);
    delete d.runner.dataset.dragging;
    d.runner.style.setProperty("--panel", `${d.next}px`);
    panelPref.set(d.next);
  };
  return (
    <div
      role="separator"
      aria-orientation="vertical"
      aria-label="Resize the math panel"
      aria-valuenow={width}
      aria-valuemin={PANEL_MIN}
      aria-valuemax={PANEL_MAX}
      tabIndex={0}
      title="Drag to resize, double-click to reset"
      className={`group w-2 shrink-0 cursor-col-resize touch-none items-center justify-center outline-none ${className ?? ""}`}
      onPointerDown={(e) => {
        const runner = e.currentTarget.closest<HTMLElement>(".runner");
        if (e.button !== 0 || !runner) return;
        e.currentTarget.setPointerCapture(e.pointerId);
        drag.current = { runner, x: e.clientX, w: width, next: width, raf: 0 };
        runner.dataset.dragging = ""; // globals.css: the iframe ignores the pointer meanwhile
      }}
      onPointerMove={(e) => {
        const d = drag.current;
        if (!d) return;
        d.next = clampPanel(d.w + e.clientX - d.x);
        d.raf ||= requestAnimationFrame(() => {
          d.raf = 0;
          d.runner.style.setProperty("--panel", `${d.next}px`);
        });
      }}
      onPointerUp={finish}
      onPointerCancel={finish}
      onLostPointerCapture={finish}
      onDoubleClick={() => panelPref.set(PANEL_DEFAULT)}
      onKeyDown={(e) => {
        const to = { ArrowLeft: width - 20, ArrowRight: width + 20, Home: PANEL_MIN, End: PANEL_MAX, Enter: PANEL_DEFAULT }[e.key];
        if (to === undefined) return;
        e.preventDefault();
        panelPref.set(clampPanel(to));
      }}
    >
      <span className="h-10 w-1 rounded-full bg-slate-300 transition-colors group-hover:bg-indigo-500 group-focus-visible:bg-indigo-600" />
    </div>
  );
}
