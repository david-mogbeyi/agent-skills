#!/usr/bin/env node
// Submits one GitHub PR review (inline comments + summary) as a single atomic
// API call, so partial posting, stale-SHA posting, and duplicate-on-retry
// cannot happen the way they could with separate `gh pr comment` calls.
//
// Usage:
//   node submit-review.mjs --pr <number> --review <path-to-review.json>
//
// review.json shape:
//   {
//     "event": "APPROVE" | "REQUEST_CHANGES" | "COMMENT",
//     "body": "<final summary markdown>",
//     "comments": [
//       { "path": "src/foo.ts", "line": 42, "side": "RIGHT", "body": "[P1] ..." }
//     ]
//   }
//
// This script never writes comment content itself — the skill authors the
// review JSON after its own review phases, and this script only transports
// it to GitHub as one atomic review.

import { execFileSync } from 'node:child_process';
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

const VALID_EVENTS = new Set(['APPROVE', 'REQUEST_CHANGES', 'COMMENT']);

function usageAndExit(message) {
  if (message) {
    process.stderr.write(`${message}\n\n`);
  }
  process.stderr.write(
    'Usage: node submit-review.mjs --pr <number> --review <path-to-review.json>\n',
  );
  process.exit(1);
}

function parseArgs(argv) {
  const args = { pr: null, review: null };

  for (let i = 0; i < argv.length; i += 1) {
    const arg = argv[i];

    if (arg === '--pr') {
      args.pr = argv[i + 1];
      i += 1;
    } else if (arg === '--review') {
      args.review = argv[i + 1];
      i += 1;
    } else if (arg === '--help' || arg === '-h') {
      usageAndExit();
    }
  }

  return args;
}

function readReview(path) {
  let raw;

  try {
    raw = readFileSync(path, 'utf8');
  } catch (err) {
    usageAndExit(`Could not read review file at ${path}: ${err.message}`);
  }

  let review;

  try {
    review = JSON.parse(raw);
  } catch (err) {
    usageAndExit(`Review file at ${path} is not valid JSON: ${err.message}`);
  }

  if (!VALID_EVENTS.has(review.event)) {
    usageAndExit(
      `Review "event" must be one of ${[...VALID_EVENTS].join(', ')}, got: ${review.event}`,
    );
  }

  if (typeof review.body !== 'string' || review.body.trim() === '') {
    usageAndExit('Review "body" must be a non-empty string.');
  }

  if (!Array.isArray(review.comments)) {
    usageAndExit('Review "comments" must be an array (use [] for none).');
  }

  for (const comment of review.comments) {
    if (
      typeof comment.path !== 'string' ||
      typeof comment.line !== 'number' ||
      typeof comment.body !== 'string'
    ) {
      usageAndExit(
        `Every comment needs a string "path", numeric "line", and string "body". Got: ${JSON.stringify(comment)}`,
      );
    }
  }

  return review;
}

function gh(args) {
  return execFileSync('gh', args, { encoding: 'utf8' });
}

function main() {
  const { pr, review: reviewPath } = parseArgs(process.argv.slice(2));

  if (!pr || !/^\d+$/.test(pr)) {
    usageAndExit('Missing or invalid --pr <number>.');
  }

  if (!reviewPath) {
    usageAndExit('Missing --review <path-to-review.json>.');
  }

  const review = readReview(reviewPath);

  const ownerRepo = gh(['repo', 'view', '--json', 'nameWithOwner', '-q', '.nameWithOwner']).trim();

  const prJson = JSON.parse(
    gh(['pr', 'view', pr, '--json', 'state,headRefOid,author']),
  );

  if (prJson.state !== 'OPEN') {
    usageAndExit(`PR #${pr} is not open (state: ${prJson.state}). Refusing to post a review.`);
  }

  const authenticatedLogin = JSON.parse(gh(['api', 'user'])).login;
  const isSelfReview = authenticatedLogin === prJson.author.login;
  const effectiveEvent =
    review.event === 'REQUEST_CHANGES' && isSelfReview
      ? 'COMMENT'
      : review.event;

  const payload = {
    commit_id: prJson.headRefOid,
    event: effectiveEvent,
    body: review.body,
    comments: review.comments.map((comment) => ({
      path: comment.path,
      line: comment.line,
      side: comment.side ?? 'RIGHT',
      body: comment.body,
    })),
  };

  const tmpDir = mkdtempSync(join(tmpdir(), 'pr-review-'));
  const tmpFile = join(tmpDir, 'review-payload.json');

  try {
    writeFileSync(tmpFile, JSON.stringify(payload), 'utf8');

    const response = JSON.parse(
      gh([
        'api',
        `repos/${ownerRepo}/pulls/${pr}/reviews`,
        '-X',
        'POST',
        '--input',
        tmpFile,
      ]),
    );

    const fallbackNote =
      effectiveEvent === review.event
        ? ''
        : ' using COMMENT because GitHub forbids requesting changes on your own pull request';

    process.stdout.write(
      `Posted review ${response.id} (${response.html_url}) on ${ownerRepo}#${pr} at ${prJson.headRefOid}${fallbackNote}\n`,
    );
  } finally {
    rmSync(tmpDir, { recursive: true, force: true });
  }
}

try {
  main();
} catch (err) {
  process.stderr.write(`submit-review.mjs failed: ${err.message}\n`);
  process.exit(1);
}
