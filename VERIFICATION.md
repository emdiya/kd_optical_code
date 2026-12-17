# Verification record

## Completed in the delivery workspace

- Package name/version and example path dependency checked.
- Parsed four YAML documents (package, example, analysis options and CI).
- Checked all local Dart imports and exports resolve to existing source files.
- Parsed the independent decoder Python script with Python AST.
- Compared a Python translation of the QR alignment-center calculation
  against eight known version vectors: 2, 7, 14, 21, 28, 32, 35, 40.
- Reviewed the quiet zone, QR structural mask, color validation,
  animation lifecycle, export resource cleanup and public API at source level.

## Not executed

The workspace had no Flutter or Dart executable (checked PATH and filesystem).
The dependency registry probe did not complete. No large SDK installation was
attempted. Therefore the following are **unverified**:

- Dart formatting, Flutter dependency resolution and compilation.
- Flutter static analysis, Dart documentation generation and widget/unit tests.
- PNG/SVG runtime export and actual independent QR decoder round trips.
- Physical-device QR scanner compatibility, including Unicode, high-density
  codes, low light and different camera distances.
- Web example compilation and native platform behavior.
- Animation appearance, frame rates, app lifecycle and accessibility in practice.
- Flutter SDK/dependency version constraints, current package name availability,
  pub.dev dry-run and publication score.

The included tests and GitHub Actions workflow are intended to verify these
areas; they are not evidence of passing tests yet. The independent decoder
suite uses real PNG exports from Flutter, then ZXing via Python. Run the
commands in README and RELEASE before claiming that the package is ready for
publication. The CI formatter normalizes source for validation; commit the
formatted source locally before publication to avoid dirty-tree warnings.

## Release decisions and exclusions

- MIT license, copyright KD Digital, version 0.1.0 as requested.
  Confirm actual legal copyright holder before publishing.
- Proposed Flutter 3.27 / Dart 3.6 minimum and qr 3.x dependency.
- No repository URL or verified publisher was assumed.
- The example includes a web host; native host runners must be generated
  with the installed Flutter tool (README includes instructions).
- No custom optical payload encoding, scanner, pairing backend, authentication,
  animated sphere export, native integrations or transparent QR background.
- No actual publish command was executed, and no remote repository was created.
