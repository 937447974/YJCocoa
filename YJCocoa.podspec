#
# Be sure to run `pod lib lint YJCocoa.podspec' to ensure this is a
# valid spec before submitting.
#
# Any lines starting with a # are optional, but their use is encouraged
# To learn more about a Podspec see https://guides.cocoapods.org/syntax/podspec.html
# To see working Podspecs in the CocoaPods repo see https://github.com/CocoaPods/Specs/
#

# 注册pod权限：pod trunk register 937447974@qq.com '阳君' --description='YJCocoa'
# 文档发包:appledoc -c "阳君" --company-id "com.YJ" -p YJCocoa -v 3.0.0 -o ./Documentation ./Cocoa
# 验证podspec命令：pod spec lint YJCocoa.podspec --verbose --allow-warnings 
# pod发包：pod trunk push YJCocoa.podspec --verbose --allow-warnings
# pod开发环境：#pod 'YJCocoa', :git => 'https://github.com/937447974/YJCocoa.git'

Pod::Spec.new do |s|
    s.name     = 'YJCocoa'
    s.version  = '26.12.23'
    s.summary  = 'A short description of YJCocoa.'
    s.homepage = 'https://github.com/阳君/YJCocoa'
    s.license  = { :type => 'MIT', :file => 'LICENSE' }
    s.author   = { '阳君' => '937447974@qq.com' }
    s.source   = { :git => 'https://github.com/937447974/YJCocoa.git', :tag => s.version.to_s }

    # ――― Platform
    s.platform     = :ios, '15.0'
    s.swift_versions = ['5.0']

    # ——— File patterns
    s.source_files = ['YJCocoa/Cocoa/**/*','YJCocoa/Classes/**/*']
    s.exclude_files = 'YJCocoa/Cocoa/SPMHeaders/**/*'
    
end
