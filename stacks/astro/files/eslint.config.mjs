import eslint from '@eslint/js';
import tseslint from 'typescript-eslint';
import astro from 'eslint-plugin-astro';
import prettier from 'eslint-config-prettier';
import security from 'eslint-plugin-security';
import globals from 'globals';

export default [
  {
    ignores: [
      'node_modules/**',
      'dist/**',
      '.astro/**',
      '.vercel/**',
      'playwright-report/**',
      'test-results/**',
      'coverage/**',
    ],
  },
  eslint.configs.recommended,
  ...tseslint.configs.recommended,
  ...astro.configs.recommended,
  // Security rules apply to application code. Test helpers read fixtures
  // by computed path and build regexes on purpose, which these rules flag.
  { ...security.configs.recommended, files: ['src/**/*.{ts,js,mjs,astro}'] },
  {
    files: ['**/*.config.{js,mjs,ts}', 'tests/**/*.{ts,js}'],
    languageOptions: {
      globals: { ...globals.node },
    },
  },
  prettier,
];
