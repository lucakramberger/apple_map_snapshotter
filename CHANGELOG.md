# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-01-18

### Added
- Initial release of the `AppleMapSnapshotter` plugin
- Support for generating static Apple Maps snapshots on iOS
- Customizable snapshot dimensions (width, height)
- Adjustable zoom level (0-20)
- Theme support (light, dark, auto)
- High-DPI/Retina display support
- Parameter validation with descriptive error messages
- Platform check with `UnsupportedError` for non-iOS platforms
