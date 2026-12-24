#!/usr/bin/env node

import {execFileSync} from 'node:child_process';
import {mkdir, readFile, writeFile} from 'node:fs/promises';
import {resolve} from 'node:path';

import sharp from 'sharp';

import {
  canonicalVariantPath,
  parseNamedArguments,
  readJson,
  repositoryDirectory,
  requiredVariants,
  resolveCaptureLocales,
  resolveScreenshotCases,
  sha256,
  siteDirectory,
  validateManualVersion,
  validateScreenshotRegistry,
} from './manual-lib.mjs';

const options = parseNamedArguments(process.argv.slice(2));
const version = String(options.version ?? 'development');
const captureDirectory = resolve(
  String(options['capture-dir'] ?? `../build/manual_capture/${version}`),
);
const outputRoot = resolve(
  String(options['output-root'] ?? '../build/manual_media'),
);
const outputDirectory = resolve(outputRoot, version);
// Overridable so the shard/merge contract can be exercised against a small
// synthetic registry instead of the real 134-case matrix.
const registry = await readJson(
  resolve(
    String(options.registry ?? resolve(siteDirectory, 'metadata/screenshot-cases.json')),
  ),
);

validateManualVersion(version);
const registryErrors = validateScreenshotRegistry(registry);
if (registryErrors.length > 0) {
  throw new Error(registryErrors.join('\n'));
}
const captureLocales = resolveCaptureLocales(options.locales, registry.locales);
const capturedCases = new Set(
  resolveScreenshotCases(options.cases, registry.cases).map(
    (screenshotCase) => screenshotCase.id,
  ),
);
const skipManifest = options['skip-manifest'] === true;
const manifestOnly = options['manifest-only'] === true;

if (skipManifest && manifestOnly) {
  throw new Error('Use either --skip-manifest or --manifest-only, not both.');
}

if (version !== 'development' && options['allow-release-overwrite'] !== true) {
  try {
    await readFile(resolve(outputDirectory, 'manifest.json'));
    throw new Error(
      `Release media ${version} already exists. Release screenshot sets are immutable.`,
    );
  } catch (error) {
    if (error.code !== 'ENOENT') throw error;
  }
}

const appCommit =
  process.env.LOTTI_COMMIT ??
  execFileSync('git', ['rev-parse', 'HEAD'], {
    cwd: repositoryDirectory,
    encoding: 'utf8',
  }).trim();
const generatedAt =
  process.env.SOURCE_DATE_EPOCH !== undefined
    ? new Date(Number(process.env.SOURCE_DATE_EPOCH) * 1000).toISOString()
    : execFileSync('git', ['show', '-s', '--format=%cI', appCommit], {
        cwd: repositoryDirectory,
        encoding: 'utf8',
      }).trim();
const manifestCases = [];
// A release tag publishes even when a capture is broken: the missing image
// comes from an already published catalog and is listed as stale.
const fallbackUrl = options['fallback-url'];
const stale = [];
let captured = 0;

if (!manifestOnly) {
  for (const screenshotCase of registry.cases) {
    if (!capturedCases.has(screenshotCase.id)) continue;
    for (const locale of captureLocales) {
      for (const variant of requiredVariants) {
        const inputPath = resolve(
          captureDirectory,
          locale,
          screenshotCase.variants[variant],
        );
        const relativeOutputPath = canonicalVariantPath(
          screenshotCase.id,
          variant,
          locale,
          registry.defaultLocale,
        );
        const outputPath = resolve(outputDirectory, relativeOutputPath);
        await mkdir(resolve(outputPath, '..'), {recursive: true});
        let input;
        try {
          input = await readFile(inputPath);
        } catch (error) {
          if (error.code !== 'ENOENT' || !fallbackUrl) throw error;
          const response = await fetch(`${fallbackUrl}/${relativeOutputPath}`);
          if (!response.ok) {
            throw new Error(
              `No capture and no fallback for ${relativeOutputPath} (HTTP ${response.status}).`,
            );
          }
          await writeFile(outputPath, Buffer.from(await response.arrayBuffer()));
          stale.push(relativeOutputPath);
          continue;
        }
        captured += 1;
        await sharp(input)
          .webp({quality: 88, effort: 5, smartSubsample: true})
          .toFile(outputPath);
      }
    }
  }
}

if (stale.length > 0) {
  // Nothing captured at all is a broken build, not a few broken tests.
  if (captured === 0) {
    throw new Error('Every screenshot is missing; refusing to publish fallbacks only.');
  }
  console.log(`::warning::${stale.length} stale screenshot(s): ${stale.join(', ')}`);
  if (options['stale-report']) {
    await writeFile(String(options['stale-report']), `${stale.join('\n')}\n`);
  }
}

if (skipManifest) {
  console.log(
    `Converted ${capturedCases.size} screenshot case(s) to ${outputDirectory}; ` +
      `captured locales: ${captureLocales.join(', ')}.`,
  );
  process.exit(0);
}

for (const screenshotCase of registry.cases) {
  const locales = {};
  for (const locale of registry.locales) {
    const variants = {};
    for (const variant of requiredVariants) {
      const relativeOutputPath = canonicalVariantPath(
        screenshotCase.id,
        variant,
        locale,
        registry.defaultLocale,
      );
      const outputPath = resolve(outputDirectory, relativeOutputPath);
      const output = await readFile(outputPath);
      const metadata = await sharp(output).metadata();

      variants[variant] = {
        path: relativeOutputPath,
        width: metadata.width,
        height: metadata.height,
        bytes: output.byteLength,
        sha256: sha256(output),
      };
    }
    locales[locale] = {variants};
  }
  manifestCases.push({
    id: screenshotCase.id,
    title: screenshotCase.title,
    sourceTest: screenshotCase.sourceTest,
    locales,
  });
}

const manifest = {
  schemaVersion: 2,
  version,
  defaultLocale: registry.defaultLocale,
  locales: registry.locales,
  generatedAt,
  appCommit,
  cases: manifestCases,
};
await mkdir(outputDirectory, {recursive: true});
await writeFile(
  resolve(outputDirectory, 'manifest.json'),
  `${JSON.stringify(manifest, null, 2)}\n`,
);

console.log(
  `Wrote ${manifestCases.length} screenshot case(s) to ${outputDirectory}; ` +
    `${manifestOnly ? 'media unchanged' : `captured locales: ${captureLocales.join(', ')}; captured cases: ${capturedCases.size}`}.`,
);
