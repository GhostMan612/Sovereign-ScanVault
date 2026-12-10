# As Above, So Below. As Within, So Without.
# The Future Dictates the Past and the Past is Always Present.

$ErrorActionPreference = 'Stop'

if (-not (Test-Path 'android')) {
    flutter create --platforms=android --org=com.toxiccreationz --project-name=sovereign_scanvault .
}

$gradleTarget = 'android\app\build.gradle.kts'
$manifestTarget = 'android\app\src\main\AndroidManifest.xml'

Copy-Item -Path 'android_overlay\app\build.gradle.kts' -Destination "$gradleTarget.tmp" -Force
Move-Item -Path "$gradleTarget.tmp" -Destination $gradleTarget -Force

Copy-Item -Path 'android_overlay\app\src\main\AndroidManifest.xml' -Destination "$manifestTarget.tmp" -Force
Move-Item -Path "$manifestTarget.tmp" -Destination $manifestTarget -Force

flutter pub get
dart test test/extract/at04_field_extraction_test.dart test/summary/l2_l3_fallback_test.dart test/store/filename_sanitizer_test.dart

Write-Host 'Scaffold verified. Stage explicitly with:'
Write-Host 'git add pubspec.yaml analysis_options.yaml SCOPE_LOCK.md bootstrap.ps1 lib/ test/ android/ android_overlay/'
