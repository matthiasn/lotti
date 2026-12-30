'use strict';

// The options html-minifier has under other names. Both callers set the two
// `remove…TypeAttributes` to the same value, and it has one option for both.
const renamed = ({
  removeScriptTypeAttributes,
  removeStyleLinkTypeAttributes,
  sortClassName,
  ...options
} = {}) => ({
  ...options,
  removeDefaultTypeAttributes: Boolean(
    removeScriptTypeAttributes && removeStyleLinkTypeAttributes,
  ),
  sortClassNames: Boolean(sortClassName),
});

// html-minifier has no CommonJS entry, so it is imported at the first call.
exports.minify = async (html, options) => {
  const {minify} = await import('html-minifier');
  return minify(html, renamed(options));
};
