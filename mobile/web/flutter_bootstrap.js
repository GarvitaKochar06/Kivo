{{flutter_js}}
{{flutter_build_config}}

// A repo rename must not mix an older cached dashboard with the new shell.
for (const build of _flutter.buildConfig.builds) {
  if (build.mainJsPath) build.mainJsPath += '?v=spendex-1.2.1';
}
_flutter.loader.load();
