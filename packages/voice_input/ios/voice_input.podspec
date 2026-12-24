Pod::Spec.new do |s|
  s.name             = 'voice_input'
  s.version          = '0.0.1'
  s.summary          = 'Native microphone analysis for following a singer.'
  s.description      = <<-DESC
Native microphone analysis for following a singer.
                       DESC
  s.homepage         = 'https://github.com'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Cantapp' => '' }
  s.source           = { :path => '.' }
  s.source_files = 'voice_input/Sources/voice_input/**/*'
  s.dependency 'Flutter'
  s.platform = :ios, '15.0'

  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'

  s.resource_bundles = {'voice_input_privacy' => ['voice_input/Sources/voice_input/PrivacyInfo.xcprivacy']}
end
