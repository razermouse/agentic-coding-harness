import { readFileSync } from 'node:fs';
import { join } from 'node:path';

import { describe, it, expect } from 'vitest';

// Keeps the baseline security headers in vercel.json (.claude/rules/security.md § Headers and
// third parties). This reads the file, so it proves
// vercel.json says the right thing, not that Vercel serves it: `astro dev` ignores vercel.json.
// Header names are compared case-insensitively, as they are on the wire.

interface HeaderPair {
  key: string;
  value: string;
}

interface HeaderRule {
  source: string;
  has?: unknown;
  missing?: unknown;
  headers: HeaderPair[];
}

const REQUIRED_HEADERS = [
  { key: 'X-Content-Type-Options', value: 'nosniff' },
  { key: 'X-Frame-Options', value: 'DENY' },
  { key: 'Referrer-Policy', value: 'strict-origin-when-cross-origin' },
  { key: 'Permissions-Policy', value: 'camera=(), microphone=(), geolocation=()' },
] as const;

// None arrives without a task of its own (HSTS: Vercel sends its own; CSP, in report-only or
// enforcing mode: needs a planned rollout). When a task adds one, move it out of this list.
const REFUSED_HEADERS = [
  'Strict-Transport-Security',
  'Content-Security-Policy',
  'Content-Security-Policy-Report-Only',
] as const;

const vercelConfig = JSON.parse(readFileSync(join(process.cwd(), 'vercel.json'), 'utf8')) as {
  headers: HeaderRule[];
};

const allPairs = vercelConfig.headers.flatMap((rule) => rule.headers);

function findPair(name: string): HeaderPair | undefined {
  return allPairs.find((pair) => pair.key.toLowerCase() === name.toLowerCase());
}

describe('security headers in vercel.json', () => {
  for (const required of REQUIRED_HEADERS) {
    it(`sends ${required.key}: ${required.value}`, () => {
      const matches = allPairs.filter(
        (pair) => pair.key.toLowerCase() === required.key.toLowerCase(),
      );
      expect(matches.map((pair) => pair.value)).toEqual([required.value]);
    });
  }

  it('applies every required header on all hosts, with no has or missing condition', () => {
    for (const required of REQUIRED_HEADERS) {
      const rules = vercelConfig.headers.filter((rule) =>
        rule.headers.some((pair) => pair.key.toLowerCase() === required.key.toLowerCase()),
      );
      expect(rules, required.key).toHaveLength(1);
      expect(rules[0]?.source, required.key).toBe('/(.*)');
      expect(rules[0]?.has, required.key).toBeUndefined();
      expect(rules[0]?.missing, required.key).toBeUndefined();
    }
  });

  it('sends exactly the required headers from that rule, and nothing else', () => {
    const rule = vercelConfig.headers.find((candidate) =>
      candidate.headers.some(
        (pair) => pair.key.toLowerCase() === REQUIRED_HEADERS[0].key.toLowerCase(),
      ),
    );
    const keys = (rule?.headers ?? []).map((pair) => pair.key.toLowerCase()).sort();
    expect(keys).toEqual(REQUIRED_HEADERS.map((header) => header.key.toLowerCase()).sort());
  });

  for (const refused of REFUSED_HEADERS) {
    it(`does not send ${refused} (needs its own task)`, () => {
      expect(findPair(refused)).toBeUndefined();
    });
  }
});
