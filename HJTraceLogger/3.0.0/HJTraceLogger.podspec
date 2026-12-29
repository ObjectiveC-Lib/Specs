Pod::Spec.new do |s|
  s.name         = 'HJTraceLogger'
  s.version      = '3.0.0'
  s.summary      = 'Logging on CocoaLumberjack: encrypted Mars xlog files per account, Telnet and HTTP remote viewing, log export.'
  s.description  = <<-DESC
    HJTraceLogger is a logging library for iOS apps, built on its own CocoaLumberjack
    pipeline: Tencent Mars xlog files (compressed, ECC encrypted, one directory per
    account), live viewing over Telnet and HTTP on the local network in DEBUG builds, and
    zip export of the files. Code logs with HJLogInfo and friends in Objective-C and Swift
    after a single `@import HJTraceLogger;` or `import HJTraceLogger`; the app's own
    DDLogInfo lines stay in the app's CocoaLumberjack loggers.
  DESC
  s.homepage     = 'https://github.com/ObjectiveC-Lib/HJTraceLogger'
  s.license      = { :type => 'MIT', :file => 'LICENSE' }
  s.author       = { 'navy' => 'lzxy169@gmail.com' }
  s.source       = { :git => 'https://github.com/ObjectiveC-Lib/HJTraceLogger.git', :tag => s.version.to_s }

  s.ios.deployment_target = '15.0'
  s.swift_version = '5.9'
  # Notices of the code in mars.xcframework (Licenses/README.md); kept in the Pods checkout.
  s.preserve_paths = 'Licenses/*'
  s.requires_arc = true

  # The same files as the SPM targets HJTraceLogger and HJTraceLoggerSwift, in one module:
  # only include/HJTraceLogger is public, the folders of the parts are internal.
  s.source_files        = 'Sources/HJTraceLogger/**/*.{h,m,mm}',
                          'Sources/HJTraceLoggerSwift/*.swift'
  s.public_header_files = 'Sources/HJTraceLogger/include/HJTraceLogger/*.h'
  s.resource_bundles    = { 'HJTraceLogger_Privacy' => ['Sources/HJTraceLogger/PrivacyInfo.xcprivacy'] }
  # Built by Scripts/build_mars.sh (Tencent/mars 6aa5b567, xlog only, static).
  s.vendored_frameworks = 'Frameworks/mars.xcframework'
  s.frameworks          = 'UIKit', 'Security'
  s.libraries           = 'z', 'c++'
  # Internal only: HJTraceLogger writes through a DDLog of its own. Its public headers do not
  # import CocoaLumberjack; an app that logs with DDLogInfo imports it itself.
  s.dependency 'CocoaLumberjack', '~> 3.10'

  internal_headers = %w[Core Networking Telnet HTTP Mars Export Facade]
    .map { |part| "\"${PODS_TARGET_SRCROOT}/Sources/HJTraceLogger/#{part}\"" }.join(' ')

  # The Objective-C tests (the internal parts, the public API, the HJLog macros with one
  # import) and a Swift test of `import HJTraceLogger`. The other Swift tests are SPM only:
  # they import HJTraceLoggerSwift, the module name there. CocoaLumberjack/Swift for the
  # Swift test that logs with DDLogInfo too.
  s.test_spec 'Tests' do |ts|
    ts.dependency 'CocoaLumberjack/Swift', '~> 3.10'
    ts.source_files = 'Tests/HJTraceLogger{Core,Networking,Telnet,HTTP,Mars,Export,Facade,Readme}Tests/**/*.{h,m,mm}',
                      'Tests/HJTraceLoggerPodSwiftTests/*.swift',
                      'Tests/HJXlogTestSupport/**/*.{h,m}'
    # XCTest in current Xcode is built for iOS 17; a 15.0 test bundle gets ld warnings.
    # Only the test bundle is raised, the library stays at 15.0.
    ts.pod_target_xcconfig = {
      'IPHONEOS_DEPLOYMENT_TARGET' => '17.0',
      'HEADER_SEARCH_PATHS' => "$(inherited) \"${PODS_TARGET_SRCROOT}/Tests/HJXlogTestSupport/include\" #{internal_headers}",
    }
  end
end
