import katex from 'katex';
import 'katex/dist/katex.min.css'; // bundled locally by Vite: no CDN
import { useMemo } from 'react';

export function Tex({ tex, display = false }: { tex: string; display?: boolean }) {
  const html = useMemo(() => katex.renderToString(tex, { throwOnError: false, displayMode: display }), [tex, display]);
  return <span dangerouslySetInnerHTML={{ __html: html }} />;
}
