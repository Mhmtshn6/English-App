# Kelime Kilidi — WordWidget (WidgetKit) hedefini Runner.xcodeproj'a ekler.
#
# Mac/Xcode olmadan çalışabilmek için Codemagic derlemesinde çağrılır:
#   ruby ios/scripts/add_widget_target.rb
# Tekrar çalıştırılırsa hiçbir şeyi bozmaz (hedef zaten varsa çıkar).

require 'xcodeproj'

ROOT = File.expand_path('..', __dir__) # ios/
PROJECT_PATH = File.join(ROOT, 'Runner.xcodeproj')
APP_ID = 'com.mehmetsahin.english'
WIDGET = 'WordWidget'
WIDGET_ID = "#{APP_ID}.#{WIDGET}"

project = Xcodeproj::Project.open(PROJECT_PATH)
runner = project.targets.find { |t| t.name == 'Runner' } or abort('Runner hedefi yok')

if project.targets.any? { |t| t.name == WIDGET }
  puts "#{WIDGET} hedefi zaten var, atlanıyor."
  exit 0
end

# --- Dosya grupları -----------------------------------------------------------
group = project.main_group.new_group(WIDGET, WIDGET)
swift_ref = group.new_reference('WordWidget.swift')
group.new_reference('Info.plist')
group.new_reference('WordWidget.entitlements')

runner_group = project.main_group['Runner'] or abort('Runner grubu yok')
unless runner_group.files.any? { |f| f.path == 'Runner.entitlements' }
  runner_group.new_reference('Runner.entitlements')
end

# Widget, sürüm numarasını uygulamayla aynı tutmak için Flutter'ın ürettiği
# Generated.xcconfig'i (FLUTTER_BUILD_NAME / FLUTTER_BUILD_NUMBER) temel alır.
flutter_group = project.main_group['Flutter'] or abort('Flutter grubu yok')
# Flutter grubunun kendi klasör yolu yok; dosyalar "Flutter/..." yoluyla kayıtlı.
generated = flutter_group.files.find { |f| f.path.to_s.end_with?('Generated.xcconfig') } ||
            flutter_group.new_reference('Flutter/Generated.xcconfig')
puts "Widget temel ayar dosyası: #{generated.real_path}"

# --- Hedef ---------------------------------------------------------------------
widget = project.new_target(:app_extension, WIDGET, :ios, '16.0', nil, :swift)
widget.add_file_references([swift_ref])
unless widget.build_configurations.any? { |c| c.name == 'Profile' }
  widget.add_build_configuration('Profile', :release)
end

widget.build_configurations.each do |config|
  config.base_configuration_reference = generated
  s = config.build_settings
  s['PRODUCT_NAME'] = '$(TARGET_NAME)'
  s['PRODUCT_BUNDLE_IDENTIFIER'] = WIDGET_ID
  s['INFOPLIST_FILE'] = "#{WIDGET}/Info.plist"
  s['GENERATE_INFOPLIST_FILE'] = 'NO'
  s['CODE_SIGN_ENTITLEMENTS'] = "#{WIDGET}/#{WIDGET}.entitlements"
  s['IPHONEOS_DEPLOYMENT_TARGET'] = '16.0'
  s['SWIFT_VERSION'] = '5.0'
  s['TARGETED_DEVICE_FAMILY'] = '1'
  s['SKIP_INSTALL'] = 'YES'
  s['APPLICATION_EXTENSION_API_ONLY'] = 'YES'
  s['LD_RUNPATH_SEARCH_PATHS'] = ['$(inherited)', '@executable_path/Frameworks',
                                  '@executable_path/../../Frameworks']
  s['MARKETING_VERSION'] = '$(FLUTTER_BUILD_NAME)'
  s['CURRENT_PROJECT_VERSION'] = '$(FLUTTER_BUILD_NUMBER)'
  s['SWIFT_OPTIMIZATION_LEVEL'] = config.name == 'Debug' ? '-Onone' : '-O'
  s['ENABLE_BITCODE'] = 'NO'
end

# --- Runner: App Group yetkisi + widget'ı uygulamaya göm ----------------------
runner.build_configurations.each do |config|
  config.build_settings['CODE_SIGN_ENTITLEMENTS'] = 'Runner/Runner.entitlements'
end

runner.add_dependency(widget)

embed = runner.new_copy_files_build_phase('Embed Foundation Extensions')
embed.symbol_dst_subfolder_spec = :plug_ins
build_file = embed.add_file_reference(widget.product_reference, true)
build_file.settings = { 'ATTRIBUTES' => ['RemoveHeadersOnCopy'] }

# Flutter projelerinde "Cycle inside Runner" hatasını önlemek için gömme adımı
# "Thin Binary" betiğinden önce gelmeli.
runner.build_phases.delete(embed)
thin = runner.build_phases.index { |p| p.respond_to?(:name) && p.name == 'Thin Binary' }
runner.build_phases.insert(thin || runner.build_phases.length, embed)

project.save
puts "#{WIDGET} hedefi eklendi (#{WIDGET_ID})."
