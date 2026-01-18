import Flutter
import UIKit
import MapKit

/// A Flutter plugin that generates static Apple Maps snapshots.
///
/// This plugin uses `MKMapSnapshotter` to create high-quality map images
/// without loading a full interactive map view.
public class AppleMapSnapshotterPlugin: NSObject, FlutterPlugin {
    
    /// Registers the plugin with the Flutter engine.
    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(
            name: "com.apple_map_snapshotter.package/channel",
            binaryMessenger: registrar.messenger()
        )
        let instance = AppleMapSnapshotterPlugin()
        registrar.addMethodCallDelegate(instance, channel: channel)
    }
    
    /// Handles method calls from Flutter.
    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "createSnapshot":
            guard let args = call.arguments as? [String: Any] else {
                result(FlutterError(
                    code: "INVALID_ARGUMENTS",
                    message: "Arguments must be a dictionary",
                    details: nil
                ))
                return
            }
            createSnapshot(args: args, result: result)
            
        default:
            result(FlutterMethodNotImplemented)
        }
    }
    
    /// Creates a map snapshot with the given parameters.
    ///
    /// - Parameters:
    ///   - args: Dictionary containing latitude, longitude, width, height, zoomLevel, and theme
    ///   - result: Flutter result callback
    private func createSnapshot(args: [String: Any], result: @escaping FlutterResult) {
        // Extract and validate required parameters
        guard
            let latitude = args["latitude"] as? Double,
            let longitude = args["longitude"] as? Double,
            let width = args["width"] as? Double,
            let height = args["height"] as? Double,
            let zoomLevel = args["zoomLevel"] as? Double
        else {
            result(FlutterError(
                code: "MISSING_PARAMS",
                message: "Required parameters: latitude, longitude, width, height, zoomLevel",
                details: nil
            ))
            return
        }
        
        // Get optional theme parameter
        let theme = args["theme"] as? String ?? "auto"
        
        // Create location and region
        let location = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
        
        // Convert zoom level to coordinate span
        // Formula: spanDelta = 2^(14 - zoomLevel)
        // Lower zoomLevel values = more zoomed out (larger span)
        // Higher zoomLevel values = more zoomed in (smaller span)
        let spanDelta = pow(2, (14 - zoomLevel))
        let span = MKCoordinateSpan(latitudeDelta: spanDelta, longitudeDelta: spanDelta)
        let region = MKCoordinateRegion(center: location, span: span)
        
        // Configure snapshot options
        let options = MKMapSnapshotter.Options()
        options.region = region
        options.mapType = .standard
        
        // Apply device scale for high-quality (Retina) output
        let scale = UIScreen.main.scale
        options.size = CGSize(width: width * scale, height: height * scale)
        options.scale = scale
        
        // Apply theme based on user preference (iOS 13+)
        if #available(iOS 13.0, *) {
            switch theme.lowercased() {
            case "dark":
                options.traitCollection = UITraitCollection(userInterfaceStyle: .dark)
            case "light":
                options.traitCollection = UITraitCollection(userInterfaceStyle: .light)
            case "auto":
                // Use the current system appearance
                options.traitCollection = UITraitCollection.current
            default:
                options.traitCollection = UITraitCollection(userInterfaceStyle: .light)
            }
        }
        
        // Create and start the snapshotter
        let snapshotter = MKMapSnapshotter(options: options)
        
        snapshotter.start { [weak self] snapshot, error in
            // Dispatch result callback on main thread
            DispatchQueue.main.async {
                self?.handleSnapshotResult(snapshot: snapshot, error: error, result: result)
            }
        }
    }
    
    /// Handles the snapshot result and sends it back to Flutter.
    ///
    /// - Parameters:
    ///   - snapshot: The generated map snapshot, if successful
    ///   - error: Any error that occurred during snapshot generation
    ///   - result: Flutter result callback
    private func handleSnapshotResult(
        snapshot: MKMapSnapshotter.Snapshot?,
        error: Error?,
        result: @escaping FlutterResult
    ) {
        // Handle errors
        if let error = error {
            result(FlutterError(
                code: "SNAPSHOT_ERROR",
                message: error.localizedDescription,
                details: nil
            ))
            return
        }
        
        // Ensure we have a valid snapshot
        guard let snapshot = snapshot else {
            result(nil)
            return
        }
        
        // Convert the snapshot image to PNG data
        if let imageData = snapshot.image.pngData() {
            result(FlutterStandardTypedData(bytes: imageData))
        } else {
            result(FlutterError(
                code: "CONVERSION_ERROR",
                message: "Failed to convert snapshot to PNG format",
                details: nil
            ))
        }
    }
}
