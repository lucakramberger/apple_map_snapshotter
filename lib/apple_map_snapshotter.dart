/// A Flutter plugin to generate static Apple Maps snapshots on iOS.
///
/// This plugin uses the native MapKit `MKMapSnapshotter` to create
/// high-quality static map images without loading a full interactive map.
///
/// ## Platform Support
///
/// This plugin only works on **iOS**. On other platforms, methods will throw
/// an [UnsupportedError].
///
/// ## Example
///
/// ```dart
/// import 'package:apple_map_snapshotter/apple_map_snapshotter.dart';
///
/// final bytes = await AppleMapSnapshotter.getSnapshot(
///   latitude: 37.7749,
///   longitude: -122.4194,
///   width: 300,
///   height: 200,
///   zoomLevel: 12,
/// );
///
/// if (bytes != null) {
///   // Display the snapshot
///   Image.memory(bytes);
/// }
/// ```
library apple_map_snapshotter;

export 'src/apple_map_snapshotter_impl.dart';
export 'src/snapshot_theme.dart';
