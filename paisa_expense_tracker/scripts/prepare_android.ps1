$ErrorActionPreference = 'Stop'

Write-Host 'Preparing the Android platform folder for Paisa...' -ForegroundColor Cyan
flutter create --platforms=android --org com.paisa --project-name paisa_expense_tracker .
if ($LASTEXITCODE -ne 0) {
    throw 'Flutter could not generate the Android platform folder.'
}
Write-Host 'Android platform files are ready.' -ForegroundColor Green
$manifest = Join-Path (Get-Location) 'android/app/src/main/AndroidManifest.xml'
if (Test-Path $manifest) {
    $content = Get-Content $manifest -Raw
    $content = $content -replace 'android:label="[^"]*"', 'android:label="Paisa"'
    Set-Content -Path $manifest -Value $content -Encoding UTF8
}
Write-Host 'Next run: flutter pub get' -ForegroundColor Yellow
