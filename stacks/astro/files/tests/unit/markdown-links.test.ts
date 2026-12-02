import { existsSync, readdirSync, readFileSync, statSync } from 'node:fs';
import { basename, dirname, join, relative, resolve } from 'node:path';

import { describe, it, expect } from 'vitest';

// Guard against links and `tasks/…md` paths that point nowhere (tasks/README.md § Folders).
// Task files move between folders as their Status changes, so every move can break links.
//
// What it checks:
//  - Markdown links and images with a relative target, in every .md under tasks/, docs/ and
//    .claude/ plus CLAUDE.md and README.md. Anchors (#heading) are stripped, not checked.
//    Reference-style definitions ("[x]: path") are not read; none exist in the scanned files.
//  - `tasks/…md` paths in code and config files (src/, tests/ and an explicit root list, so
//    the test never reads .env) and, in the scanned Markdown, only inside inline code spans.
// Fenced code blocks are skipped. Inline code spans follow CommonMark: a run of N backticks
// is closed only by a run of exactly N. Links inside a span are skipped.

const ROOT = process.cwd();
const CODE_EXTENSIONS = ['.astro', '.ts', '.css', '.yml', '.mjs', '.cjs'];
const CODE_ROOT_FILES = [
  'astro.config.mjs',
  '.env.example',
  '.gitignore',
  'playwright.config.ts',
] as const;
const SKIPPED_FOLDERS = new Set(['node_modules', '.git', 'dist', '.astro']);

// Placeholders that are links on purpose. Each is matched by file and by raw target.
// _TEMPLATE.md's links are written for its copies in tasks/<folder>/, two levels down.
const ALLOWLIST = [{ file: 'tasks/_TEMPLATE.md', target: '../../CLAUDE.md' }] as const;

// Minimum files read and links or paths checked per root, so a scan that matches nothing fails.
// Raise each to about half the real count as the project grows.
const MINIMUMS = {
  tasks: { files: 2, checked: 2 },
  docs: { files: 1, checked: 0 },
  '.claude': { files: 20, checked: 20 },
  'CLAUDE.md': { files: 1, checked: 5 },
  'README.md': { files: 1, checked: 1 },
  src: { files: 3, checked: 0 },
  tests: { files: 3, checked: 0 },
  'root files': { files: 3, checked: 0 },
} as const;

type RootName = keyof typeof MINIMUMS;

const TASK_PATH_PATTERN = /(?<![\w./-])tasks\/[A-Za-z0-9._/-]+\.md/g;
const LINK_PATTERN =
  /!?\[[^\]]*\]\(\s*(<[^>]*>|[^\s)]*)(?:\s+(?:"[^"]*"|'[^']*'|\([^)]*\)))?\s*\)/g;
// A bare file name that looks like a task file, inside a code span. It must exist somewhere under tasks/ (or .claude/agents/, where the agent files such as docs-author.md live).
const BARE_TASK_NAME_PATTERN =
  /(?<![\w./#-])((?:\d+\.[\w.]*-|chore-|docs-|fix-|feat-|content-|refactor-)[\w.-]*\.md)(?![\w-])/g;
const FENCE_PATTERN = /^\s*(`{3,}|~{3,})/;

interface Problem {
  file: string;
  line: number;
  target: string;
}

interface RootResult {
  files: number;
  checked: number;
  problems: Problem[];
}

interface CodeSpan {
  start: number;
  inner: string;
}

function walk(directory: string, shouldInclude: (name: string) => boolean): string[] {
  if (!existsSync(directory)) return [];
  return readdirSync(directory, { withFileTypes: true }).flatMap((entry) => {
    const path = join(directory, entry.name);
    if (entry.isDirectory())
      return SKIPPED_FOLDERS.has(entry.name) ? [] : walk(path, shouldInclude);
    return shouldInclude(entry.name) ? [path] : [];
  });
}

function lineOf(text: string, index: number): number {
  return text.slice(0, index).split('\n').length;
}

function blank(text: string): string {
  return text.replace(/[^\n]/g, ' ');
}

// Replaces the lines of fenced code blocks with spaces, keeping every line number.
// Also reports the line of a fence that is never closed.
function maskFences(text: string): { masked: string; unclosedFenceLine: number | null } {
  const lines = text.split('\n');
  let openFence: string | null = null;
  let openFenceLine = 0;
  const masked = lines
    .map((line, index) => {
      const match = FENCE_PATTERN.exec(line);
      if (openFence === null) {
        if (match && !(match[1].startsWith('`') && line.slice(match[0].length).includes('`'))) {
          openFence = match[1];
          openFenceLine = index + 1;
          return blank(line);
        }
        return line;
      }
      const isClosing =
        match !== null &&
        match[1][0] === openFence[0] &&
        match[1].length >= openFence.length &&
        line.slice(match[0].length).trim() === '';
      if (isClosing) openFence = null;
      return blank(line);
    })
    .join('\n');
  return { masked, unclosedFenceLine: openFence === null ? null : openFenceLine };
}

// A backtick after an odd number of backslashes is a literal character, not a span delimiter.
function isEscaped(text: string, index: number): boolean {
  let backslashes = 0;
  while (text[index - 1 - backslashes] === '\\') backslashes += 1;
  return backslashes % 2 === 1;
}

// Finds inline code spans. Returns the text with each span blanked, and the spans' inner text.
function maskCodeSpans(text: string): { masked: string; spans: CodeSpan[] } {
  const spans: CodeSpan[] = [];
  let masked = '';
  let position = 0;
  while (position < text.length) {
    if (text[position] !== '`' || isEscaped(text, position)) {
      masked += text[position];
      position += 1;
      continue;
    }
    let runEnd = position;
    while (text[runEnd] === '`') runEnd += 1;
    const runLength = runEnd - position;
    let search = runEnd;
    let closeStart = -1;
    while (search < text.length) {
      if (text[search] !== '`') {
        search += 1;
        continue;
      }
      let closeEnd = search;
      while (text[closeEnd] === '`') closeEnd += 1;
      if (closeEnd - search === runLength) {
        closeStart = search;
        break;
      }
      search = closeEnd;
    }
    const inner = closeStart === -1 ? '' : text.slice(runEnd, closeStart);
    if (closeStart === -1 || /\n[ \t]*\n/.test(inner)) {
      masked += text.slice(position, runEnd);
      position = runEnd;
      continue;
    }
    spans.push({ start: runEnd, inner });
    masked += blank(text.slice(position, closeStart + runLength));
    position = closeStart + runLength;
  }
  return { masked, spans };
}

function isRelative(target: string): boolean {
  return !/^([a-z][a-z0-9+.-]*:|#|\/)/i.test(target);
}

function isAllowed(file: string, target: string): boolean {
  return ALLOWLIST.some((entry) => entry.file === file && entry.target === target);
}

function decode(path: string): string {
  try {
    return decodeURIComponent(path);
  } catch {
    return path;
  }
}

// What the checker needs to know about the tree. The real run reads the disk; the fixtures
// at the bottom of this file use an in-memory tree.
interface TreeContext {
  exists: (absolutePath: string) => boolean;
  isFile: (absolutePath: string) => boolean;
  taskFileNames: Set<string>;
}

function checkMarkdownText(
  file: string,
  directory: string,
  text: string,
  context: TreeContext,
): { checked: number; problems: Problem[] } {
  const fences = maskFences(text);
  const { masked, spans } = maskCodeSpans(fences.masked);
  const problems: Problem[] = [];
  let checked = 0;

  if (fences.unclosedFenceLine !== null) {
    problems.push({ file, line: fences.unclosedFenceLine, target: 'code fence is never closed' });
  }

  for (const match of masked.matchAll(LINK_PATTERN)) {
    const raw = match[1].replace(/^<|>$/g, '');
    if (!isRelative(raw) || raw === '') continue;
    checked += 1;
    const resolved = resolve(directory, decode(raw.split('#')[0]));
    if (context.isFile(resolved) || isAllowed(file, raw)) continue;
    problems.push({ file, line: lineOf(masked, match.index), target: raw });
  }

  for (const span of spans) {
    for (const match of span.inner.matchAll(TASK_PATH_PATTERN)) {
      checked += 1;
      if (context.exists(resolve(ROOT, match[0]))) continue;
      problems.push({ file, line: lineOf(text, span.start + match.index), target: match[0] });
    }
  }

  for (const span of spans) {
    for (const match of span.inner.matchAll(BARE_TASK_NAME_PATTERN)) {
      checked += 1;
      if (context.taskFileNames.has(match[1])) continue;
      problems.push({ file, line: lineOf(text, span.start + match.index), target: match[1] });
    }
  }
  return { checked, problems };
}

const diskContext: TreeContext = {
  exists: (path) => existsSync(path),
  isFile: (path) => existsSync(path) && statSync(path).isFile(),
  taskFileNames: new Set(
    ['tasks', join('.claude', 'agents')].flatMap((folder) =>
      walk(join(ROOT, folder), (name) => name.endsWith('.md')).map((path) => basename(path)),
    ),
  ),
};

function checkMarkdownFile(path: string): { checked: number; problems: Problem[] } {
  return checkMarkdownText(
    relative(ROOT, path),
    dirname(path),
    readFileSync(path, 'utf8'),
    diskContext,
  );
}

function checkCodeFile(path: string): { checked: number; problems: Problem[] } {
  const file = relative(ROOT, path);
  const text = readFileSync(path, 'utf8');
  const problems: Problem[] = [];
  let checked = 0;
  for (const match of text.matchAll(TASK_PATH_PATTERN)) {
    checked += 1;
    if (existsSync(resolve(ROOT, match[0]))) continue;
    problems.push({ file, line: lineOf(text, match.index), target: match[0] });
  }
  return { checked, problems };
}

function scan(
  paths: string[],
  check: (path: string) => { checked: number; problems: Problem[] },
): RootResult {
  const result: RootResult = { files: paths.length, checked: 0, problems: [] };
  for (const path of paths) {
    const outcome = check(path);
    result.checked += outcome.checked;
    result.problems.push(...outcome.problems);
  }
  return result;
}

const isMarkdown = (name: string) => name.endsWith('.md');
const isCode = (name: string) => CODE_EXTENSIONS.some((extension) => name.endsWith(extension));
const existingRootFiles = (names: readonly string[]) =>
  names.map((name) => join(ROOT, name)).filter((path) => existsSync(path));

const results: Record<RootName, RootResult> = {
  tasks: scan(walk(join(ROOT, 'tasks'), isMarkdown), checkMarkdownFile),
  docs: scan(walk(join(ROOT, 'docs'), isMarkdown), checkMarkdownFile),
  '.claude': scan(walk(join(ROOT, '.claude'), isMarkdown), checkMarkdownFile),
  'CLAUDE.md': scan(existingRootFiles(['CLAUDE.md']), checkMarkdownFile),
  'README.md': scan(existingRootFiles(['README.md']), checkMarkdownFile),
  src: scan(walk(join(ROOT, 'src'), isCode), checkCodeFile),
  tests: scan(walk(join(ROOT, 'tests'), isCode), checkCodeFile),
  'root files': scan(existingRootFiles(CODE_ROOT_FILES), checkCodeFile),
};

describe('relative links and tasks/…md paths', () => {
  it('finds every root config file the scan expects to read', () => {
    expect(existingRootFiles(CODE_ROOT_FILES)).toHaveLength(CODE_ROOT_FILES.length);
  });

  for (const root of Object.keys(MINIMUMS) as RootName[]) {
    it(`reads enough files and checks enough links or paths in ${root}`, () => {
      const { files, checked } = results[root];
      expect(
        files,
        `${root}: ${files} files read, minimum ${MINIMUMS[root].files}`,
      ).toBeGreaterThanOrEqual(MINIMUMS[root].files);
      expect(
        checked,
        `${root}: ${checked} links or paths checked, minimum ${MINIMUMS[root].checked}`,
      ).toBeGreaterThanOrEqual(MINIMUMS[root].checked);
    });
  }

  it('has no link or path that points to a file that does not exist', () => {
    const problems = Object.values(results).flatMap((result) => result.problems);
    const report = problems.map((p) => `${p.file}:${p.line} -> ${p.target}`);
    expect(report, `${report.length} unresolved:\n${report.join('\n')}`).toEqual([]);
  });
});

// The checker itself, on small in-memory trees. Paths are joined from pieces so the scan of
// tests/ doesn't read these made-up paths as real ones.
const T = 'tasks' + '/';
const AGENTS = '.claude' + '/agents/';
const DRAFT_FILE = `${T}draft/a.md`;

function fixtureContext(files: string[]): TreeContext {
  const known = new Set(files.map((file) => resolve(ROOT, file)));
  const folders = new Set([...known].flatMap((file) => [dirname(file), dirname(dirname(file))]));
  return {
    exists: (path) => known.has(path) || folders.has(path),
    isFile: (path) => known.has(path),
    taskFileNames: new Set(
      files
        .filter((file) => file.startsWith(T) || file.startsWith(AGENTS))
        .map((file) => file.split('/').pop() ?? ''),
    ),
  };
}

function problemsFor(text: string, files: string[] = [DRAFT_FILE]) {
  return checkMarkdownText(DRAFT_FILE, resolve(ROOT, `${T}draft`), text, fixtureContext(files))
    .problems;
}

const targetsFor = (text: string, files?: string[]) =>
  problemsFor(text, files).map((problem) => problem.target);

describe('the checker, on in-memory fixtures', () => {
  it('flags a bare task file name in a code span when no such task file exists', () => {
    expect(targetsFor('See `fix-gone-task.md` for details.')).toEqual(['fix-gone-task.md']);
    expect(targetsFor('See `a.md` and `fix-real.md`.', [`${T}draft/fix-real.md`])).toEqual([]);
  });

  it('does not take a name that starts with digits but has no dot for a task name', () => {
    expect(targetsFor('See `02-technical-architecture.md`.')).toEqual([]);
    expect(targetsFor('See `1.Z.9-missing-brief.md`.')).toEqual(['1.Z.9-missing-brief.md']);
  });

  it('knows the agent files, which are not task files', () => {
    expect(targetsFor('See `docs-author.md`.')).toEqual(['docs-author.md']);
    expect(targetsFor('See `docs-author.md`.', [DRAFT_FILE, `${AGENTS}docs-author.md`])).toEqual(
      [],
    );
  });

  it('flags a link whose target is a directory', () => {
    expect(targetsFor('[folder](../completed/)', [`${T}completed/x.md`])).toEqual([
      '../completed/',
    ]);
  });

  it('flags a code fence that is never closed', () => {
    const problems = problemsFor('Intro\n\n```\ncode with no end\n');
    expect(problems).toHaveLength(1);
    expect(problems[0].line).toBe(3);
  });

  it('does not treat a backslash-escaped backtick as the start of a code span', () => {
    expect(problemsFor(`A literal \\\`${T}nope.md\` is not code.`)).toEqual([]);
    expect(targetsFor(`A real \`${T}nope.md\` is.`)).toEqual([`${T}nope.md`]);
  });

  it('still passes a link to a file and a path that exists', () => {
    expect(problemsFor(`[x](./a.md) and \`${DRAFT_FILE}\``)).toEqual([]);
  });
});
