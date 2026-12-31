# As Above, So Below. As Within, So Without.
# The Future Dictates the Past and the Past is Always Present.

$ErrorActionPreference = 'Stop'

if (-not (Test-Path 'android')) {
    flutter create --platforms=android --org=com.sovereign --project-name=sovereign_scanvault .
}

if (Test-Path 'test\widget_test.dart') {
    Remove-Item -Path 'test\widget_test.dart' -Force
}

if (Test-Path '.metadata') {
    Remove-Item -Path '.metadata' -Force
}

if (Test-Path 'android\app\src\main\kotlin\com\sovereign\sovereign_scanvault') {
    Remove-Item -Path 'android\app\src\main\kotlin\com\sovereign\sovereign_scanvault' -Recurse -Force
}

$rootGradleTarget = 'android\build.gradle.kts'
$gradleTarget = 'android\app\build.gradle.kts'
$manifestTarget = 'android\app\src\main\AndroidManifest.xml'
$mainActivityDir = 'android\app\src\main\kotlin\com\sovereign\scanvault'
$mainActivityTarget = "$mainActivityDir\MainActivity.kt"

Copy-Item -Path 'android_overlay\build.gradle.kts' -Destination "$rootGradleTarget.tmp" -Force
Move-Item -Path "$rootGradleTarget.tmp" -Destination $rootGradleTarget -Force

Copy-Item -Path 'android_overlay\app\build.gradle.kts' -Destination "$gradleTarget.tmp" -Force
Move-Item -Path "$gradleTarget.tmp" -Destination $gradleTarget -Force

Copy-Item -Path 'android_overlay\app\src\main\AndroidManifest.xml' -Destination "$manifestTarget.tmp" -Force
Move-Item -Path "$manifestTarget.tmp" -Destination $manifestTarget -Force

New-Item -ItemType Directory -Path $mainActivityDir -Force | Out-Null
Copy-Item -Path 'android_overlay\app\src\main\kotlin\com\sovereign\scanvault\MainActivity.kt' -Destination "$mainActivityTarget.tmp" -Force
Move-Item -Path "$mainActivityTarget.tmp" -Destination $mainActivityTarget -Force

if (Test-Path 'android_overlay\app\proguard-rules.pro') {
    $proguardTarget = 'android\app\proguard-rules.pro'
    Copy-Item -Path 'android_overlay\app\proguard-rules.pro' -Destination "$proguardTarget.tmp" -Force
    Move-Item -Path "$proguardTarget.tmp" -Destination $proguardTarget -Force
}

if (Test-Path 'android_overlay\app\src\main\res') {
    Copy-Item -Path 'android_overlay\app\src\main\res\*' -Destination 'android\app\src\main\res' -Recurse -Force
}

flutter pub get
dart test test/extract/at04_field_extraction_test.dart test/summary/l2_l3_fallback_test.dart test/store/filename_sanitizer_test.dart

Write-Host 'Scaffold verified. Stage explicitly with:'
Write-Host 'git add pubspec.yaml pubspec.lock analysis_options.yaml SCOPE_LOCK.md bootstrap.ps1 assets/ lib/ test/ android/ android_overlay/'
