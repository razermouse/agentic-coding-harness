import { execFileSync } from 'node:child_process';
import { existsSync, readFileSync, statSync } from 'node:fs';
import { join } from 'node:path';

import { describe, it, expect } from 'vitest';

// Fails if a file tracked by git contains something shaped like a secret
// (.claude/rules/security.md § Secrets). This detects a secret after it's committed;
// it can't prevent a leak. A pushed secret is compromised, so the fix is to rotate it.
//
// What it reads: only the files `git ls-files` lists, so `.env` and other untracked files are
// never read. Binary files are skipped: `git ls-files --eol` marks them `i/-text` (git's own
// binary detection). `dist/` isn't tracked, so it isn't scanned.
//
// What it never prints: the matched text. Failures give only file, line and pattern name, and
// no value passed to `expect` contains matched text, because Vitest prints compared values.
//
// Every prefix is joined from pieces at run time, so this file can't match its own patterns.
// The minimum lengths are a choice, not the providers' (none documents a length): they're long
// enough that placeholders don't match. Add a pattern, with a sample, for each new provider.

interface SecretPattern {
  name: string;
  source: string;
  regex: RegExp;
}

const _ = '_';

function pattern(name: string, regexSource: string, source: string): SecretPattern {
  return { name, source, regex: new RegExp(regexSource, 'g') };
}

const PATTERNS: SecretPattern[] = [
  pattern(
    'Stripe secret or restricted key',
    `\\b(?:sk|rk)${_}(?:live|test)${_}[A-Za-z0-9]{20,}`,
    'https://docs.stripe.com/keys',
  ),
  pattern(
    'Stripe webhook signing secret',
    `\\bwhsec${_}[A-Za-z0-9]{20,}`,
    'https://docs.stripe.com/webhooks',
  ),
  pattern(
    'Resend API key',
    `\\bre${_}[A-Za-z0-9]{16,}`,
    'https://resend.com/docs/api-reference/introduction',
  ),
  pattern(
    'GitHub token',
    `\\b(?:ghp|gho|ghu|ghr)${_}[A-Za-z0-9]{30,}`,
    'https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/about-authentication-to-github',
  ),
  pattern(
    'GitHub App installation token',
    `\\bghs${_}[A-Za-z0-9_.-]{30,}`,
    'https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/about-authentication-to-github',
  ),
  pattern(
    'GitHub fine-grained personal access token',
    `\\bgithub${_}pat${_}[A-Za-z0-9_]{30,}`,
    'https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/about-authentication-to-github',
  ),
  pattern(
    'Vercel personal access token',
    `\\bvcp${_}[A-Za-z0-9]{20,}`,
    'https://vercel.com/docs/accounts/access-tokens',
  ),
  pattern(
    'PEM private key header',
    `-{5}BEGIN (?:[A-Z]+ )*PRIVATE KEY-{5}`,
    'RFC 7468 § 2 (textual encoding header)',
  ),
];

const LEAK_ADVICE =
  'If this is a real secret, rotate it at the source first, then remove it ' +
  '(.claude/rules/security.md § Secrets).';

// A scan that silently reads nothing must fail. Raise this to about half the tracked text
// files as the project grows (`git ls-files | wc -l`).
const MINIMUM_FILES_READ = 40;

interface Finding {
  file: string;
  line: number;
  name: string;
}

function findSecrets(file: string, text: string): Finding[] {
  const findings: Finding[] = [];
  const lines = text.split('\n');
  lines.forEach((lineText, index) => {
    for (const { name, regex } of PATTERNS) {
      regex.lastIndex = 0;
      if (regex.test(lineText)) findings.push({ file, line: index + 1, name });
    }
  });
  return findings;
}

function patternNamesIn(text: string): string[] {
  return findSecrets('sample', text).map((finding) => finding.name);
}

function report(findings: Finding[]): string {
  return findings.map((f) => `${f.file}:${f.line} looks like a ${f.name}`).join('\n');
}

function trackedTextFiles(): string[] {
  const output = execFileSync('git', ['ls-files', '--eol', '-z'], { encoding: 'utf8' });
  return output
    .split('\0')
    .filter((entry) => entry !== '')
    .flatMap((entry) => {
      const [flags, path] = entry.split('\t');
      return flags.startsWith('i/-text') ? [] : [path];
    })
    .filter((path) => existsSync(path) && statSync(path).isFile());
}

describe('tracked files contain no secrets', () => {
  const files = trackedTextFiles();

  it('reads enough tracked files', () => {
    expect(
      files.length,
      `${files.length} text files read, minimum ${MINIMUM_FILES_READ}`,
    ).toBeGreaterThanOrEqual(MINIMUM_FILES_READ);
  });

  it('finds nothing shaped like a secret', () => {
    const findings = files.flatMap((file) =>
      findSecrets(file, readFileSync(join(process.cwd(), file), 'utf8')),
    );
    const summary = report(findings);
    expect(findings.length, `${summary}\n\n${LEAK_ADVICE}`).toBe(0);
  });
});

// The matcher on its own. Each sample is built at run time, so this file never contains one.
const body = (length: number) => 'Ab1'.repeat(Math.ceil(length / 3)).slice(0, length);
const PEM_WORDS = ['RSA ', 'EC ', 'OPENSSH ', ''];

const SAMPLES: { name: string; text: string }[] = [
  { name: 'Stripe secret or restricted key', text: `sk${_}live${_}${body(24)}` },
  { name: 'Stripe secret or restricted key', text: `sk${_}test${_}${body(24)}` },
  { name: 'Stripe secret or restricted key', text: `rk${_}live${_}${body(24)}` },
  { name: 'Stripe secret or restricted key', text: `rk${_}test${_}${body(24)}` },
  { name: 'Stripe webhook signing secret', text: `whsec${_}${body(32)}` },
  { name: 'Resend API key', text: `re${_}${body(24)}` },
  { name: 'GitHub token', text: `ghp${_}${body(36)}` },
  { name: 'GitHub token', text: `gho${_}${body(36)}` },
  { name: 'GitHub token', text: `ghu${_}${body(36)}` },
  { name: 'GitHub token', text: `ghr${_}${body(36)}` },
  { name: 'GitHub App installation token', text: `ghs${_}${body(36)}` },
  { name: 'GitHub App installation token', text: `ghs${_}12345${_}${body(20)}.${body(20)}` },
  { name: 'GitHub fine-grained personal access token', text: `github${_}pat${_}${body(40)}` },
  { name: 'Vercel personal access token', text: `vcp${_}${body(24)}` },
  ...PEM_WORDS.map((words) => ({
    name: 'PEM private key header',
    text: `${'-'.repeat(5)}BEGIN ${words}PRIVATE KEY${'-'.repeat(5)}`,
  })),
];

// Placeholders and mentions that must not match, joined from pieces.
const PLACEHOLDERS = [
  `sk${_}test${_}xxx`,
  `rk${_}live${_}…`,
  `whsec${_}`,
  `re${_}`,
  `re${_}test${_}key`,
  `re${_}[A-Za-z0-9]{8,}`,
  `${'-'.repeat(5)}BEGIN … PRIVATE KEY${'-'.repeat(5)}`,
];

describe('the matcher', () => {
  it('has a sample for every pattern', () => {
    const sampled = new Set(SAMPLES.map((sample) => sample.name));
    expect(PATTERNS.filter((p) => !sampled.has(p.name)).map((p) => p.name)).toEqual([]);
  });

  it('names a source for every pattern', () => {
    expect(PATTERNS.filter((p) => p.source === '').map((p) => p.name)).toEqual([]);
  });

  for (const [index, sample] of SAMPLES.entries()) {
    it(`catches sample ${index + 1} (${sample.name})`, () => {
      expect(patternNamesIn(`const value = '${sample.text}';`)).toEqual([sample.name]);
    });
  }

  it('never puts the matched text in a failure message', () => {
    for (const sample of SAMPLES) {
      const findings = findSecrets('fixture.ts', `key: ${sample.text}`);
      const message = report(findings);
      expect(findings.length).toBe(1);
      expect(message.includes(sample.text)).toBe(false);
      expect(message.includes(body(16))).toBe(false);
    }
  });

  it('does not flag the placeholders already in the repo', () => {
    const flagged = PLACEHOLDERS.map((text, index) => ({ index, names: patternNamesIn(text) }))
      .filter((result) => result.names.length > 0)
      .map((result) => `placeholder ${result.index + 1}: ${result.names.join(', ')}`);
    expect(flagged).toEqual([]);
  });

  it('does not flag a key prefix inside a longer word', () => {
    expect(patternNamesIn(`are${_}${body(24)} my${_}sk${_}live${_}${body(24)}`)).toEqual([]);
  });
});
