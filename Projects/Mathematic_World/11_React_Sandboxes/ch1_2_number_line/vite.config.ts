import { defineConfig } from 'vitest/config';
import react from '@vitejs/plugin-react';

export default defineConfig({
  plugins: [react()],
  base: './', // relative asset paths: dist/ opens from any folder
  test: { environment: 'node', include: ['src/**/*.test.ts'] },
});
