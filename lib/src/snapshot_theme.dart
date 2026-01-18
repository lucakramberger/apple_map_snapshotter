/// The theme/appearance mode for the map snapshot.
///
/// This enum controls the visual appearance of the generated map snapshot.
/// It corresponds to the iOS user interface style.
enum AppleMapSnapshotTheme {
  /// Light mode map appearance.
  ///
  /// The map will be rendered with a light color scheme, suitable for
  /// light-themed apps or daytime use.
  light,

  /// Dark mode map appearance.
  ///
  /// The map will be rendered with a dark color scheme, suitable for
  /// dark-themed apps or nighttime use.
  dark,

  /// Automatically matches the system appearance.
  ///
  /// The map will use the current system appearance setting. If the device
  /// is in dark mode, the map will be dark; otherwise, it will be light.
  auto,
}
