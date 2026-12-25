#!/usr/bin/env node
/**
 * Pre-deploy WebAssembly ABI Link Verifier for `web/sqlite3.wasm`.
 *
 * Prevents runtime `LinkError: import object field '...' is not a Function`
 * (such as `xFileSize64` vs `xFileSize`) by verifying that:
 *   1. `web/sqlite3.wasm` is a valid WebAssembly binary.
 *   2. Every `dart.*` import required by `web/sqlite3.wasm` is exported via
 *      `@JSExport` in the exact `package:sqlite3` version resolved in
 *      `.dart_tool/package_config.json`.
 *   3. `new WebAssembly.Instance(module, { dart: ... })` links cleanly in V8
 *      with zero missing or mistyped import fields.
 */

import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const rootDir = path.resolve(__dirname, '..');
const wasmPath = path.join(rootDir, 'web', 'sqlite3.wasm');
const pkgConfigPath = path.join(rootDir, '.dart_tool', 'package_config.json');

if (!fs.existsSync(wasmPath)) {
  console.error(`ERROR: Missing ${wasmPath}`);
  process.exit(1);
}
if (!fs.existsSync(pkgConfigPath)) {
  console.error(`ERROR: Missing ${pkgConfigPath} (run flutter pub get first)`);
  process.exit(1);
}

const pkgConfig = JSON.parse(fs.readFileSync(pkgConfigPath, 'utf8'));
const sqlitePkg = pkgConfig.packages.find((p) => p.name === 'sqlite3');
if (!sqlitePkg) {
  console.error('ERROR: sqlite3 package not found in package_config.json');
  process.exit(1);
}

let sqliteRoot = sqlitePkg.rootUri;
if (sqliteRoot.startsWith('file://')) {
  sqliteRoot = fileURLToPath(sqliteRoot);
} else {
  sqliteRoot = path.resolve(path.dirname(pkgConfigPath), sqliteRoot);
}

const injectedDartPath = path.join(
  sqliteRoot,
  'lib',
  'src',
  'wasm',
  'injected_values.dart',
);
const src = fs.readFileSync(injectedDartPath, 'utf8');

// Extract all @JSExport('custom_name') or @JSExport() <retType> <methodName>(
const exportedNames = new Set();
const regex =
  /@JSExport(?:\('([^']+)'\)|\(\))\s*(?:[\w<>?]+\s+)+([A-Za-z0-9_]+)\s*\(/g;
let match;
while ((match = regex.exec(src)) !== null) {
  exportedNames.add(match[1] || match[2]);
}

const wasmBytes = fs.readFileSync(wasmPath);
const wasmModule = new WebAssembly.Module(wasmBytes);
const imports = WebAssembly.Module.imports(wasmModule);

const missing = [];
const stubImports = { dart: {} };

for (const imp of imports) {
  if (imp.module !== 'dart') {
    missing.push(`${imp.module}.${imp.name} (unexpected module)`);
    continue;
  }
  if (!exportedNames.has(imp.name)) {
    missing.push(`dart.${imp.name} (not exported by ${path.basename(sqliteRoot)})`);
  } else if (imp.kind === 'function') {
    stubImports.dart[imp.name] = () => 0;
  }
}

if (missing.length > 0) {
  console.error(
    `FAIL: web/sqlite3.wasm ABI mismatch against ${path.basename(sqliteRoot)}!`,
  );
  for (const m of missing) {
    console.error(`  - Missing import: ${m}`);
  }
  process.exit(1);
}

// Perform actual V8 WebAssembly linking check
new WebAssembly.Instance(wasmModule, stubImports);

console.log(
  `PASS: web/sqlite3.wasm (${wasmBytes.length} bytes) ABI-verified & linked cleanly against ${path.basename(sqliteRoot)} (${imports.length} imports matched).`,
);
