// @ts-check
import { defineConfig } from 'astro/config';
import sitemap from '@astrojs/sitemap';
import vercel from '@astrojs/vercel';
import tailwindcss from '@tailwindcss/vite';

// https://astro.build/config
export default defineConfig({
  site: '{{SITE_URL}}',
  output: 'static',
  adapter: vercel({}),
  // Astro 7 changed the default to 'jsx', which strips whitespace between
  // elements and can silently remove spaces in rendered copy. `true` keeps
  // the Astro 5/6 behaviour.
  compressHTML: true,
  integrations: [sitemap({ filter: (page) => !/\/dev\//.test(page) })],
  vite: {
    plugins: [tailwindcss()],
  },
});
