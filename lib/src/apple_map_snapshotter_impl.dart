import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';

import 'snapshot_theme.dart';

/// A utility class to generate static Apple Maps snapshots on iOS.
///
/// This class uses the native iOS `MKMapSnapshotter` API to create
/// map images that can be displayed without loading a full interactive map.
///
/// ## Platform Support
///
/// This plugin only works on iOS. On other platforms, methods will throw
/// an [UnsupportedError].
///
/// ## Example
///
/// ```dart
/// final snapshot = await AppleMapSnapshotter.getSnapshot(
///   latitude: 37.7749,
///   longitude: -122.4194,
///   width: 300,
///   height: 200,
///   zoomLevel: 12,
/// );
///
/// if (snapshot != null) {
///   // Use the snapshot bytes to display an image
///   Image.memory(snapshot);
/// }
/// ```
///
/// ## Zoom Levels
///
/// The zoom level controls how close the map appears:
/// - `0-3`: World/continent view
/// - `4-6`: Country view
/// - `7-9`: State/region view
/// - `10-12`: City view
/// - `13-15`: Neighborhood view
/// - `16-18`: Street view
/// - `19-20`: Building view
class AppleMapSnapshotter {
  AppleMapSnapshotter._();

  /// The method channel used to communicate with the native iOS code.
  static const MethodChannel _channel = MethodChannel(
    'com.apple_map_snapshotter.package/channel',
  );

  /// Creates a static snapshot of Apple Maps for the given coordinates.
  ///
  /// Returns the snapshot as PNG image bytes ([Uint8List]), or `null`
  /// if the snapshot could not be generated.
  ///
  /// ## Parameters
  ///
  /// * [latitude] - The latitude coordinate for the center of the map.
  ///   Must be between -90 and 90.
  /// * [longitude] - The longitude coordinate for the center of the map.
  ///   Must be between -180 and 180.
  /// * [width] - The width of the snapshot in logical pixels (default: 300).
  ///   Must be a positive value.
  /// * [height] - The height of the snapshot in logical pixels (default: 200).
  ///   Must be a positive value.
  /// * [zoomLevel] - The zoom level, roughly 0 to 20 (default: 10).
  ///   Higher values are more zoomed in.
  /// * [theme] - The appearance mode for the map (default: auto).
  ///
  /// ## Throws
  ///
  /// * [UnsupportedError] if called on a non-iOS platform.
  /// * [ArgumentError] if any parameter is invalid.
  /// * [PlatformException] if the native snapshot generation fails.
  ///
  /// ## Example
  ///
  /// ```dart
  /// final bytes = await AppleMapSnapshotter.getSnapshot(
  ///   latitude: 48.8566,
  ///   longitude: 2.3522,
  ///   width: 400,
  ///   height: 300,
  ///   zoomLevel: 14,
  ///   theme: AppleMapSnapshotTheme.dark,
  /// );
  /// ```
  static Future<Uint8List?> getSnapshot({
    required double latitude,
    required double longitude,
    double width = 300,
    double height = 200,
    double zoomLevel = 10,
    AppleMapSnapshotTheme theme = AppleMapSnapshotTheme.auto,
  }) async {
    // Platform check
    if (!Platform.isIOS) {
      throw UnsupportedError(
        'AppleMapSnapshotter is only available on iOS. '
        'Current platform: ${Platform.operatingSystem}',
      );
    }

    // Validate parameters
    if (width <= 0 || height <= 0) {
      throw ArgumentError('Width and height must be positive values. '
          'Got width: $width, height: $height');
    }

    if (zoomLevel < 0 || zoomLevel > 20) {
      throw ArgumentError(
          'Zoom level must be between 0 and 20. Got: $zoomLevel');
    }

    if (latitude < -90 || latitude > 90) {
      throw ArgumentError(
          'Latitude must be between -90 and 90. Got: $latitude');
    }

    if (longitude < -180 || longitude > 180) {
      throw ArgumentError(
          'Longitude must be between -180 and 180. Got: $longitude');
    }

    final result = await _channel.invokeMethod<Uint8List>('createSnapshot', {
      'latitude': latitude,
      'longitude': longitude,
      'width': width,
      'height': height,
      'zoomLevel': zoomLevel,
      'theme': theme.name,
    });

    return result;
  }
}
