# Releasing NibMotion 0.4.0

NibMotion 0.4.0 requires Flutter 3.50 or newer and uses Flutter's standalone
`material_ui` package. `NibPageProgress.tab` now accepts its `TabController`.
Applications using Material widgets need a direct `material_ui` dependency.
See [the migration notes](../migration.md).

NibComponents 0.2.3 requires Motion `^0.3.5`, which excludes 0.4.0. Release the
separately reviewed Components 0.3.0 update before presenting the two packages
as a compatible pair on the website.

## Review the local result

Record the exact Motion candidate SHA, Flutter version and check results. Review
the package README, changelog, guides and copied examples. Run the 29-example
gallery and the queue demo locally. Review the website's 0.4.0 guides and
examples in a local build before publishing or deploying anything.

```bash
python3 tool/verify_release.py v0.4.0
flutter --version
flutter pub get
flutter analyze --fatal-infos
flutter test
python3 -m unittest discover -s tool -p 'test_*.py'
dart pub publish --dry-run
```

Validate the package example separately:

```bash
cd example
flutter pub get
flutter analyze --fatal-infos
flutter test
flutter build web --wasm -t lib/demos.dart
```

Check the CI matrix, including the macOS renderer job, and record any device or
shader paths that were not exercised. A web build does not establish physical
device rendering parity.

## Approve the exact release source

The owner must approve the final candidate SHA and the intended merge, tag and
publication actions. Do not merge, tag, publish, or deploy based on an earlier
SHA. If conflict resolution changes the tree, rerun affected checks and obtain
approval for the new SHA.

After approval, merge the reviewed PR and verify that `main` contains the
approved tree. Check pub.dev and remote tags immediately before creating
`v0.4.0`. If the version or tag already exists, stop and investigate. Push only
the approved tag. The tag-triggered `Publish to pub.dev` workflow checks the
version and runs a dry run before publication; do not run a second manual
publish. Verify the workflow uses Flutter 3.50 and the expected commit. A
package uploader must confirm the pub.dev GitHub Actions publishing setup and
any `pub.dev` environment review.

## Verify the archive and update the website

Compare the published 0.4.0 archive with the approved tree. Record its SHA-256
and confirm the README, license, library, shaders, screenshots and pubspec are
present. Install hosted `nib_motion: 0.4.0` in a fresh Flutter app and compile
the README example with `material_ui`. Then record the archive hash in the
website's `tool/motion_release_contract.json`, change `doc/website.json` from
`next` to `stable`, reimport the guide source, and rerun the website's full
preview gate. Production deployment needs separate owner approval.

Create the GitHub Release from the existing `v0.4.0` tag after archive
verification. Its notes should match the final changelog and checks.
