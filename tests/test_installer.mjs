import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';

const installer = readFileSync(new URL('../installer.iss', import.meta.url), 'utf8');
const packaging = readFileSync(new URL('../build-package.ps1', import.meta.url), 'utf8');
const staging = readFileSync(new URL('../scripts/stage-payload.mjs', import.meta.url), 'utf8');

test('installer uses the product name for its executable, folder and shortcuts', () => {
  assert.match(installer, /DefaultDirName=\{localappdata\}\\Programs\\\{#AppName\}/);
  assert.match(installer, /DefaultGroupName=\{#AppName\}/);
  assert.match(installer, /#define AppName "VacuumSeal"/);
  assert.match(installer, /#define Executable "VacuumSeal.exe"/);
  assert.doesNotMatch(installer, /SealSqueeze|SealSuite/);
  assert.match(installer, /596690BB-D4AC-4C45-A35A-5C39B158156C/);
});

test('installer does not require accepting a license', () => {
  assert.doesNotMatch(installer, /^LicenseFile=/m);
});

test('installer retains payload rollback', () => {
  assert.match(installer, /RenameFile\(SavedPayload, LivePayload\)/);
  assert.match(installer, /Name: "\{app\}\\app"; BeforeInstall: BackupPayload/);
  assert.match(packaging, /test-installer\.ps1/);
});

test('packaging stages the renamed executable and emits no portable or checksum file', () => {
  assert.match(packaging, /target\\release\\vacuumseal\.exe/);
  assert.match(staging, /target\/release\/vacuumseal\.exe/);
  assert.doesNotMatch(packaging, /Compress-Archive|SHA256SUMS|Portable\.zip/);
  assert.doesNotMatch(staging, /normalizeZipTimes/);
});

test('launched programs do not hold the payload folder as their working directory', () => {
  const section = name => installer.split(`[${name}]`)[1].split(/^\[/m)[0];
  const entries = ['Icons', 'Run'].flatMap(name => section(name).split(/\r?\n/).filter(line => line.startsWith('Name:') || line.startsWith('Filename:')));
  assert.equal(entries.length, 3);
  for (const entry of entries) assert.match(entry, /; WorkingDir: "\{app\}"(;|$)/);
  const main = readFileSync(new URL('../src-tauri/src/main.rs', import.meta.url), 'utf8');
  const setup = main.slice(main.indexOf('.setup('));
  assert.match(setup, /let directory=std::path::absolute\(&directory\)\?;/);
  const change = setup.indexOf('std::env::set_current_dir(&directory)');
  assert.ok(setup.indexOf('std::path::absolute(&directory)') < setup.indexOf('Controller::new('));
  assert.ok(change > setup.indexOf('queue.add_paths(files)'), 'relative file arguments resolve before the change');
  assert.ok(change < setup.indexOf('updater.start()'));
});

test('installed copies from before the rename can still update', () => {
  const profile = JSON.parse(readFileSync(new URL('../app_profile.json', import.meta.url), 'utf8'));
  assert.equal(profile.package_id, '{596690BB-D4AC-4C45-A35A-5C39B158156C}');
  assert.equal(profile.storage_id, 'BlubberBound');
  assert.equal(profile.previous_name, 'BlubberBound');
  const tauri = JSON.parse(readFileSync(new URL('../src-tauri/tauri.conf.json', import.meta.url), 'utf8'));
  assert.equal(tauri.identifier, 'com.mkiera.blubberbound');
  const release = readFileSync(new URL('../.github/workflows/build-release.yml', import.meta.url), 'utf8');
  assert.match(release.split('files: |')[1], /outputs\.installer \}\}\s+dist_installer\/\$\{\{ steps\.identity\.outputs\.previous_installer/);
  const alpha = readFileSync(new URL('../.github/workflows/build-test.yml', import.meta.url), 'utf8');
  assert.match(alpha, /name: \$\{\{ steps\.profile\.outputs\.previous \}\}/);
  assert.match(packaging, /previous_name\)-Setup\.exe/);
  assert.match(installer, /RegisterExtraCloseApplicationsResource\(False, Previous\)/);
});
