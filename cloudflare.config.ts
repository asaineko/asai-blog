import { defineConfig } from 'cf/config';

export default defineConfig({
  worker: {
    name: 'asai-blog',
    compatibilityDate: '2026-09-08',
    assets: { notFoundHandling: '404-page' },
  },
});
