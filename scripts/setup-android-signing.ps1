# Run interactively on the repository owner's Windows PC.
# The private key lives outside Git. Only encrypted GitHub Actions secrets are set.
$ErrorActionPreference = 'Stop'
$repo = 'KahfiFauzan/MoneyFlow'
$folder = Join-Path $env:USERPROFILE '.moneyflow-signing'
$keystore = Join-Path $folder 'moneyflow-release.p12'

if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
    throw 'GitHub CLI is required. Install with: winget install --id GitHub.cli -e. Reopen PowerShell and run gh auth login.'
}
$keytool = Get-Command keytool -ErrorAction SilentlyContinue
if ($keytool) {
    $keytoolPath = $keytool.Source
} elseif ($env:JAVA_HOME -and (Test-Path (Join-Path $env:JAVA_HOME 'bin\keytool.exe'))) {
    $keytoolPath = Join-Path $env:JAVA_HOME 'bin\keytool.exe'
} elseif (Test-Path 'C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe') {
    $keytoolPath = 'C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe'
} else {
    throw 'Java keytool was not found. Install a JDK or Android Studio, or set JAVA_HOME.'
}
& gh auth status --hostname github.com
if ($LASTEXITCODE -ne 0) { throw 'Run gh auth login first.' }

if (-not (Test-Path -LiteralPath $keystore)) {
    New-Item -ItemType Directory -Path $folder -Force | Out-Null
    Write-Host 'Create your permanent keystore password. Keep it in your password manager.'
    & $keytoolPath -genkeypair -v -keystore $keystore -storetype PKCS12 -alias moneyflow -keyalg RSA -keysize 3072 -validity 10000 -dname 'CN=MoneyFlow'
    if ($LASTEXITCODE -ne 0) { throw 'Keystore creation failed. Inspect the output before retrying.' }
} else {
    Write-Host 'Reusing your existing MoneyFlow key. It will not be regenerated.'
}
& $keytoolPath -list -v -keystore $keystore -storetype PKCS12 -alias moneyflow
if ($LASTEXITCODE -ne 0) { throw 'Unable to open the signing key.' }
Write-Host "Private keystore: $keystore"
Write-Host 'Back up this file and password securely. Never commit or send the file/password in chat.'
Write-Host 'The following commands set two encrypted GitHub Actions secrets on your own repository.'
$confirm = Read-Host 'Type YES to configure signing secrets and start the signed Android build'
if ($confirm -cne 'YES') { Write-Host 'Stopped before updating GitHub.'; exit }

[Convert]::ToBase64String([IO.File]::ReadAllBytes($keystore)) | & gh secret set MONEYFLOW_SIGNING_KEYSTORE_BASE64 --repo $repo
if ($LASTEXITCODE -ne 0) { throw 'Unable to set keystore secret. Check your GitHub permissions.' }
Write-Host 'Enter the SAME keystore password into the hidden GitHub CLI prompt.'
& gh secret set MONEYFLOW_SIGNING_PASSWORD --repo $repo
if ($LASTEXITCODE -ne 0) { throw 'Unable to set password secret.' }

& gh workflow run android-signed-release.yml --repo $repo --ref main
if ($LASTEXITCODE -ne 0) { throw 'Secrets were configured, but the workflow could not start. Open GitHub Actions and dispatch MoneyFlow Signed Android Release manually on main.' }
Write-Host 'Signed Android build requested. Check https://github.com/KahfiFauzan/MoneyFlow/actions/workflows/android-signed-release.yml'
