Pod::Spec.new do |s|
  s.name             = 'apple_map_snapshotter'
  s.version          = '1.0.0'
  s.summary          = 'Generate static Apple Maps snapshots on iOS.'
  s.description      = <<-DESC
A Flutter plugin to generate static Apple Maps snapshots using MKMapSnapshotter.
Perfect for displaying map previews without loading a full interactive map.
                       DESC
  s.homepage         = 'https://github.com/lucakramberger/apple_map_snapshotter'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Luca Kramberger' => 'luca@kramberger.dev' }
  s.source           = { :path => '.' }
  s.source_files     = 'Classes/**/*'
  s.dependency 'Flutter'
  s.platform         = :ios, '12.0'
  s.swift_version    = '5.0'
  
  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
end
