Pod::Spec.new do |s|
  s.name             = 'snapbug_flutter'
  s.version          = '1.4.0'
  s.summary          = 'Snapbug SDK for Flutter — debug inspection tool for mobile apps.'
  s.description      = <<-DESC
Snapbug SDK for Flutter. Inspect network requests, analytics events, crashes
and more in the Snapbug Desktop app.
                       DESC
  s.homepage         = 'https://github.com/nicemak/Snapbug'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Snapbug' => 'info@snapbug.ai' }
  s.source           = { :path => '.' }
  s.source_files     = 'Classes/**/*'
  s.dependency 'Flutter'
  s.platform         = :ios, '15.0'

  s.pod_target_xcconfig = {
    'DEFINES_MODULE' => 'YES',
    'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386',
  }
  s.swift_version = '5.9'

  # Vendored XCFramework from KMP SDK.
  # Build via: cd SnapbugAndroid && ./gradlew :debug-feedback:assembleXCFramework
  # Then copy build/XCFrameworks/release/SnapbugDebugFeedback.xcframework to ios/Frameworks/
  s.vendored_frameworks = 'Frameworks/SnapbugDebugFeedback.xcframework'
end
