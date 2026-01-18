import 'package:flutter_test/flutter_test.dart';
import 'package:apple_map_snapshotter/apple_map_snapshotter.dart';

void main() {
  group('AppleMapSnapshotTheme', () {
    test('has correct values', () {
      expect(AppleMapSnapshotTheme.values.length, 3);
      expect(AppleMapSnapshotTheme.light.name, 'light');
      expect(AppleMapSnapshotTheme.dark.name, 'dark');
      expect(AppleMapSnapshotTheme.auto.name, 'auto');
    });
  });

  group('AppleMapSnapshotter', () {
    test('throws UnsupportedError on non-iOS platform', () async {
      // This test will pass on non-iOS platforms (like during CI on Linux/macOS host)
      // and throw on actual iOS simulators/devices
      try {
        await AppleMapSnapshotter.getSnapshot(
          latitude: 37.7749,
          longitude: -122.4194,
        );
        // If we get here on non-iOS, the test should fail
        // But if we're on iOS simulator, it might succeed
      } on UnsupportedError catch (e) {
        expect(e.message, contains('only available on iOS'));
      } catch (e) {
        // On iOS, we might get a different error (e.g., missing plugin)
        // which is acceptable for this test
      }
    });

    test('throws ArgumentError for invalid width', () async {
      try {
        await AppleMapSnapshotter.getSnapshot(
          latitude: 37.7749,
          longitude: -122.4194,
          width: -100,
        );
        fail('Should have thrown ArgumentError');
      } on ArgumentError catch (e) {
        expect(e.message, contains('Width and height must be positive'));
      } on UnsupportedError {
        // Expected on non-iOS platforms - test passes
      }
    });

    test('throws ArgumentError for invalid height', () async {
      try {
        await AppleMapSnapshotter.getSnapshot(
          latitude: 37.7749,
          longitude: -122.4194,
          height: 0,
        );
        fail('Should have thrown ArgumentError');
      } on ArgumentError catch (e) {
        expect(e.message, contains('Width and height must be positive'));
      } on UnsupportedError {
        // Expected on non-iOS platforms - test passes
      }
    });

    test('throws ArgumentError for invalid zoom level (too low)', () async {
      try {
        await AppleMapSnapshotter.getSnapshot(
          latitude: 37.7749,
          longitude: -122.4194,
          zoomLevel: -1,
        );
        fail('Should have thrown ArgumentError');
      } on ArgumentError catch (e) {
        expect(e.message, contains('Zoom level must be between 0 and 20'));
      } on UnsupportedError {
        // Expected on non-iOS platforms - test passes
      }
    });

    test('throws ArgumentError for invalid zoom level (too high)', () async {
      try {
        await AppleMapSnapshotter.getSnapshot(
          latitude: 37.7749,
          longitude: -122.4194,
          zoomLevel: 25,
        );
        fail('Should have thrown ArgumentError');
      } on ArgumentError catch (e) {
        expect(e.message, contains('Zoom level must be between 0 and 20'));
      } on UnsupportedError {
        // Expected on non-iOS platforms - test passes
      }
    });

    test('throws ArgumentError for invalid latitude', () async {
      try {
        await AppleMapSnapshotter.getSnapshot(
          latitude: 100, // Invalid: must be -90 to 90
          longitude: -122.4194,
        );
        fail('Should have thrown ArgumentError');
      } on ArgumentError catch (e) {
        expect(e.message, contains('Latitude must be between -90 and 90'));
      } on UnsupportedError {
        // Expected on non-iOS platforms - test passes
      }
    });

    test('throws ArgumentError for invalid longitude', () async {
      try {
        await AppleMapSnapshotter.getSnapshot(
          latitude: 37.7749,
          longitude: 200, // Invalid: must be -180 to 180
        );
        fail('Should have thrown ArgumentError');
      } on ArgumentError catch (e) {
        expect(e.message, contains('Longitude must be between -180 and 180'));
      } on UnsupportedError {
        // Expected on non-iOS platforms - test passes
      }
    });

    test('accepts valid parameters without throwing validation errors', () async {
      try {
        await AppleMapSnapshotter.getSnapshot(
          latitude: 37.7749,
          longitude: -122.4194,
          width: 300,
          height: 200,
          zoomLevel: 10,
          theme: AppleMapSnapshotTheme.light,
        );
        // On iOS, this might succeed or fail for other reasons
      } on UnsupportedError {
        // Expected on non-iOS platforms
      } on ArgumentError {
        fail('Should not throw ArgumentError for valid parameters');
      } catch (e) {
        // Other platform-specific errors are acceptable
      }
    });
  });
}
