Pod::Spec.new do |s|
    s.name              = 'Loom'
    s.version           = 'SDKVERSION'
    s.summary           = 'Loom is a mobile extension to help developers create personalized experiences both in-app and through push notifications.'
    s.homepage          = 'http://textile.io/'
    s.documentation_url = 'http://docs.textile.io/'
    s.social_media_url  = 'https://twitter.com/Textile10'

    s.authors           = { 'Textile' => 'contact@textile.io' }
    s.license           = { :type => 'Commercial', :file => 'LICENSE' }

    s.platform          = :ios
    s.source            = { :http => 'https://s3.amazonaws.com/loom-ios/SDKVERSION/Loom.zip' }

    s.ios.deployment_target = '10.0'
    s.ios.vendored_frameworks = 'Loom.framework'

    s.module_name = 'Loom'
    # s.pushed_with_swift_version = '4.0'
end
