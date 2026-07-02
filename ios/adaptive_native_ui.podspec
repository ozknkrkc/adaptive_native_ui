#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint adaptive_native_ui.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'adaptive_native_ui'
  s.version          = '1.0.0'
  s.summary          = 'Adaptive platform-specific widgets for Flutter with iOS 26 native support.'
  s.description      = <<-DESC
A Flutter package that provides adaptive platform-specific widgets with native iOS 26+ designs,
traditional Cupertino widgets for older iOS versions, and Material Design for Android.
                       DESC
  s.homepage         = 'https://github.com/ozkankarakoc/adaptive_native_ui'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Ozkan Karakoc' => 'dorukbtyazilim@gmail.com' }
  s.source           = { :path => '.' }
  s.source_files = 'adaptive_native_ui/Sources/adaptive_native_ui/**/*.swift'
  s.dependency 'Flutter'
  s.platform = :ios, '13.0'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'
end
