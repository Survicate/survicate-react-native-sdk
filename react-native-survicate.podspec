require "json"
require File.join(__dir__, "ios", "survicate_ios_sdk")

package = JSON.parse(File.read(File.join(__dir__, "package.json")))
survicate_ios_sdk_version = SurvicateIosSdk.version(__dir__)
survicate_ios_sdk_sha256 = "8ad0fe7426ee0e223acb88d5f7a0275c774a67b741c5f9b2b660b00413b4e833"
folly_compiler_flags = '-DFOLLY_NO_CONFIG -DFOLLY_MOBILE=1 -DFOLLY_USE_LIBCPP=1 -Wno-comma -Wno-shorten-64-to-32'

Pod::Spec.new do |s|
  s.name         = "react-native-survicate"
  s.version      = package["version"]
  s.summary      = package["description"]
  s.description  = <<-DESC
                  React Native bindings for Survicate Mobile SDK
                   DESC
  s.homepage     = "https://github.com/Survicate/survicate-react-native-sdk"
  s.license      = "MIT"
  # s.license    = { :type => "MIT", :file => "FILE_LICENSE" }
  s.authors      = { "Survicate" => "help@survicate.com" }
  s.platforms    = { :ios => "15.0" }
  s.source       = { :git => "https://github.com/Survicate/survicate-react-native-sdk.git", :tag => "#{s.version}" }

  s.source_files = "ios/**/*.{h,mm,swift}"
  s.requires_arc = true

  s.dependency "React"
  s.vendored_frameworks = SurvicateIosSdk.install_xcframework(
    version: survicate_ios_sdk_version,
    sha256: survicate_ios_sdk_sha256,
    package_root: __dir__
  )
  s.pod_target_xcconfig = { "OTHER_LDFLAGS" => '$(inherited) -framework "Survicate"' }
  # ...
  # s.dependency "..."
  
  # Use install_modules_dependencies helper to install the dependencies if React Native version >=0.71.0.
  # See https://github.com/facebook/react-native/blob/febf6b7f33fdb4904669f99d795eba4c0f95d7bf/scripts/cocoapods/new_architecture.rb#L79.
  if respond_to?(:install_modules_dependencies, true)
    install_modules_dependencies(s)
  else
    s.dependency "React-Core"

  # Don't install the dependencies when we run `pod install` in the old architecture.
  if ENV['RCT_NEW_ARCH_ENABLED'] == '1' then
    s.compiler_flags = folly_compiler_flags + " -DRCT_NEW_ARCH_ENABLED=1"
    s.pod_target_xcconfig    = {
        "HEADER_SEARCH_PATHS" => "\"$(PODS_ROOT)/boost\"",
        "OTHER_CPLUSPLUSFLAGS" => "-DFOLLY_NO_CONFIG -DFOLLY_MOBILE=1 -DFOLLY_USE_LIBCPP=1",
        "CLANG_CXX_LANGUAGE_STANDARD" => "c++17"
    }
    s.dependency "React-Codegen"
    s.dependency "RCT-Folly"
    s.dependency "RCTRequired"
    s.dependency "RCTTypeSafety"
    s.dependency "ReactCommon/turbomodule/core"
   end
  end  
end

