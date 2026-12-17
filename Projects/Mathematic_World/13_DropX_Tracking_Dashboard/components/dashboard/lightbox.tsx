"use client";

import { Button } from "@/components/ui";
import { assetUrl } from "@/lib/format";
import { ChevronLeft, ChevronRight, X } from "lucide-react";
import { useEffect, useRef } from "react";

interface LightboxProps {
  images: { path: string; name: string }[];
  index: number;
  onIndex: (i: number) => void;
  onClose: () => void;
}

export function Lightbox({ images, index, onIndex, onClose }: LightboxProps) {
  const closeRef = useRef<HTMLButtonElement>(null);
  const img = images[index];
  const count = images.length;

  useEffect(() => {
    closeRef.current?.focus();
    const onKey = (e: KeyboardEvent) => {
      if (e.key === "Escape") {
        e.stopPropagation();
        onClose();
      } else if (e.key === "ArrowRight") onIndex((index + 1) % count);
      else if (e.key === "ArrowLeft") onIndex((index - 1 + count) % count);
    };
    window.addEventListener("keydown", onKey, true);
    return () => window.removeEventListener("keydown", onKey, true);
  }, [index, count, onIndex, onClose]);

  if (!img) return null;
  return (
    <div
      role="dialog"
      aria-modal="true"
      aria-label={`Image ${index + 1} of ${count}: ${img.name}`}
      className="fixed inset-0 z-[70] flex flex-col bg-black/85 p-4"
      onClick={onClose}
    >
      <div className="flex items-center justify-between text-sm text-white">
        <span className="truncate font-medium">
          {img.name} <span className="text-white/60">({index + 1}/{count})</span>
        </span>
        <button
          ref={closeRef}
          type="button"
          aria-label="Close"
          onClick={onClose}
          className="flex h-9 w-9 items-center justify-center rounded-lg text-white hover:bg-white/10 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-white"
        >
          <X className="h-5 w-5" />
        </button>
      </div>
      <div className="relative flex min-h-0 flex-1 items-center justify-center" onClick={(e) => e.stopPropagation()}>
        {count > 1 && (
          <Button variant="ghost" size="icon" aria-label="Previous image" onClick={() => onIndex((index - 1 + count) % count)} className="absolute left-0 text-white hover:bg-white/10">
            <ChevronLeft className="h-6 w-6" />
          </Button>
        )}
        {/* eslint-disable-next-line @next/next/no-img-element -- local API asset, not optimisable */}
        <img src={assetUrl(img.path)} alt={img.name} className="max-h-full max-w-full rounded-lg object-contain" />
        {count > 1 && (
          <Button variant="ghost" size="icon" aria-label="Next image" onClick={() => onIndex((index + 1) % count)} className="absolute right-0 text-white hover:bg-white/10">
            <ChevronRight className="h-6 w-6" />
          </Button>
        )}
      </div>
    </div>
  );
}
