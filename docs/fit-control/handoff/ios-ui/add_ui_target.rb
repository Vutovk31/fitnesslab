require 'xcodeproj'
p=Xcodeproj::Project.open('App.xcodeproj')
app=p.targets.find{|t| t.name=='App'} or abort 'App target missing'
abort 'Duplicate UI target' if p.targets.any?{|t| t.name=='FitControlUITests'}
t=p.new_target(:ui_test_bundle,'FitControlUITests',:ios,'15.0')
g=p.main_group.new_group('FitControlUITests','FitControlUITests')
f=g.new_file('FitControlUITests.swift')
t.add_file_references([f])
t.add_dependency(app)
t.build_configurations.each do |c|
 c.build_settings['PRODUCT_NAME']='FitControlUITests'
 c.build_settings['PRODUCT_BUNDLE_IDENTIFIER']='com.vutovka.fitcontrol.uitests'
 c.build_settings['GENERATE_INFOPLIST_FILE']='YES'
 c.build_settings['SWIFT_VERSION']='5.0'
 c.build_settings['TEST_TARGET_NAME']='App'
end
p.save
scheme=Xcodeproj::XCScheme.new
scheme.add_build_target(app)
scheme.add_test_target(t)
scheme.set_launch_target(app)
scheme.save_as('App.xcodeproj','FitControlAcceptance',true)
