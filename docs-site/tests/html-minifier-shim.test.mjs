import assert from 'node:assert/strict';
import {createRequire} from 'node:module';
import {dirname} from 'node:path';
import test from 'node:test';
import {fileURLToPath} from 'node:url';

const require = createRequire(import.meta.url);
const shim = fileURLToPath(
  new URL('../shims/html-minifier-terser/index.js', import.meta.url),
);

for (const user of ['@docusaurus/bundler', 'html-webpack-plugin']) {
  test(`${user} loads the shim, not html-minifier-terser`, () => {
    const from = dirname(require.resolve(user));
    assert.equal(
      require.resolve('html-minifier-terser', {paths: [from]}),
      shim,
    );
  });
}

test('the shim minifies with the options Docusaurus passes', async (t) => {
  const warnings = ['warn', 'log', 'error'].map((level) =>
    t.mock.method(console, level, () => {}),
  );
  const {minify} = require(shim);
  assert.equal(
    await minify(
      '<!DOCTYPE html PUBLIC "x"><script type="text/javascript">' +
        'var a = 1;</script><p class="b a"><!-- -->a</p><p class=""></p>',
      {
        removeComments: false,
        removeRedundantAttributes: false,
        removeEmptyAttributes: false,
        sortAttributes: false,
        sortClassName: false,
        removeScriptTypeAttributes: true,
        removeStyleLinkTypeAttributes: true,
        useShortDoctype: true,
        minifyJS: true,
      },
    ),
    '<!doctype html><script>var a=1</script>' +
      '<p class="b a"><!-- -->a</p><p class=""></p>',
  );
  // It only warns about an option it does not know.
  for (const {mock} of warnings) assert.equal(mock.callCount(), 0);
});
