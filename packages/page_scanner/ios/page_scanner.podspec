Pod::Spec.new do |s|
  s.name             = 'page_scanner'
  s.version          = '0.0.1'
  s.summary          = 'Scans paper pages into a PDF with the document camera of the system.'
  s.description      = <<-DESC
Scans paper pages into a PDF with the document camera of the system.
                       DESC
  s.homepage         = 'https://github.com'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Cantapp' => '' }
  s.source           = { :path => '.' }
  s.source_files = 'page_scanner/Sources/page_scanner/**/*'
  s.dependency 'Flutter'
  s.platform = :ios, '15.0'

  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'

end
