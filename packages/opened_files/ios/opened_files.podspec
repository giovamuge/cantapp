Pod::Spec.new do |s|
  s.name             = 'opened_files'
  s.version          = '0.0.1'
  s.summary          = 'The files the user opens with the app.'
  s.description      = <<-DESC
The files the user opens with the app.
                       DESC
  s.homepage         = 'https://github.com'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Cantapp' => '' }
  s.source           = { :path => '.' }
  s.source_files = 'opened_files/Sources/opened_files/**/*'
  s.dependency 'Flutter'
  s.platform = :ios, '15.0'

  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'

end
