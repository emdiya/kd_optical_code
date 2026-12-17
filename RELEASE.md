# Release checklist — 0.1.0

This archive is not published, and none of the included CI jobs publishes.

1. Verify package name availability on pub.dev; select a different name if
   necessary before release.
2. Create/confirm your GitHub repository. Add actual repository and issue_tracker
   URLs to pubspec.yaml. Confirm MIT copyright holder and publisher ownership.
3. Run `flutter pub get`, `dart format lib test example/lib` and commit formatting.
4. Run `flutter analyze --fatal-infos`, `flutter test --coverage`,
   and `dart doc`. Resolve all warnings, including documentation gaps.
5. Run the independent decoder fixture tests in README. Test live screen and
   print QR decoding on iOS Camera, Android Camera, Google Lens and QReader.
   Test multiple correction levels, sizes, contrast levels, and high QR versions.
6. Build and run the example on each intended platform. Generate native host
   projects with your installed SDK as needed. Confirm lifecycle, reduced
   motion and image resource disposal; profile animation on low-end hardware.
7. Capture actual screenshots or a GIF for README after visual verification.
8. Commit all code and run the CI workflow. Review dependency licenses, action
   permissions and pin GitHub Actions to reviewed commit SHAs.
9. Use `flutter pub publish --dry-run` to inspect every file and validation result.
   Optionally run `dart pub global activate pana` and `dart pub global run pana:pana .`.
10. When you have personally approved the release, tag v0.1.0 in your verified
    repository and publish manually if desired. Automated trusted publishing is
    optional future work. No credentials or auto-publish workflow are included.

Reference: https://dart.dev/tools/pub/publishing
Reference: https://dart.dev/tools/pub/cmd/pub-lish
