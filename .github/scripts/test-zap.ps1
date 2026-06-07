# OWASP ZAP 鏈湴娴嬭瘯鑴氭湰 (PowerShell)
# 鐢ㄤ簬鍦?Windows 鐜娴嬭瘯 ZAP 鎵弿閰嶇疆

param(
    [string]$TargetUrl = "http://localhost:8090"
)

Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "OWASP ZAP DAST 鏈湴娴嬭瘯" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan

$ReportDir = "./zap-reports"

Write-Host "鐩爣 URL: $TargetUrl"
Write-Host "鎶ュ憡鐩綍: $ReportDir"

# 鍒涘缓鎶ュ憡鐩綍
New-Item -ItemType Directory -Force -Path $ReportDir | Out-Null

# 姝ラ 1: 妫€鏌ョ洰鏍囧簲鐢ㄦ槸鍚﹁繍琛?
Write-Host ""
Write-Host "姝ラ 1/4: 妫€鏌ョ洰鏍囧簲鐢?.." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "$TargetUrl/actuator/health" -UseBasicParsing -TimeoutSec 5
    Write-Host "鉁?搴旂敤姝ｅ湪杩愯" -ForegroundColor Green
}
catch {
    Write-Host "鉁?搴旂敤鏈繍琛屾垨涓嶅彲杈? -ForegroundColor Red
    Write-Host "璇峰厛鍚姩搴旂敤锛歫ava -jar backend/target/EcoGo-*.jar"
    exit 1
}

# 姝ラ 2: 杩愯 ZAP 鍩虹嚎鎵弿
Write-Host ""
Write-Host "姝ラ 2/4: 杩愯 ZAP 鍩虹嚎鎵弿..." -ForegroundColor Yellow
docker run --rm --network="host" -v "${PWD}:/zap/wrk/:rw" `
    -t zaproxy/zap-stable zap-baseline.py `
    -t $TargetUrl `
    -g gen.conf `
    -r "$ReportDir/baseline-report.html" `
    -w "$ReportDir/baseline-report.md" `
    -J "$ReportDir/baseline-report.json"
    
if ($LASTEXITCODE -ne 0) {
    Write-Host "鍩虹嚎鎵弿瀹屾垚锛堝彲鑳芥湁鍛婅锛? -ForegroundColor Yellow
}

# 姝ラ 3: 杩愯 ZAP 瀹屾暣鎵弿锛堜娇鐢ㄩ厤缃枃浠讹級
Write-Host ""
Write-Host "姝ラ 3/4: 杩愯 ZAP 瀹屾暣鎵弿..." -ForegroundColor Yellow
if (Test-Path ".zap/zap-config.yaml") {
    docker run --rm --network="host" -v "${PWD}:/zap/wrk/:rw" `
        -t zaproxy/zap-stable zap-full-scan.py `
        -t $TargetUrl `
        -c .zap/zap-config.yaml `
        -r "$ReportDir/full-report.html" `
        -w "$ReportDir/full-report.md" `
        -J "$ReportDir/full-report.json"
        
    if ($LASTEXITCODE -ne 0) {
        Write-Host "瀹屾暣鎵弿瀹屾垚锛堝彲鑳芥湁鍛婅锛? -ForegroundColor Yellow
    }
}
else {
    Write-Host "鈿?鏈壘鍒?.zap/zap-config.yaml锛岃烦杩囧畬鏁存壂鎻? -ForegroundColor Yellow
}

# 姝ラ 4: 鐢熸垚鎶ュ憡鎽樿
Write-Host ""
Write-Host "姝ラ 4/4: 鐢熸垚鎶ュ憡鎽樿..." -ForegroundColor Yellow
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "鎵弿鎶ュ憡宸茬敓鎴? -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan

Get-ChildItem -Path $ReportDir -Filter "*.html" -ErrorAction SilentlyContinue | ForEach-Object {
    Write-Host "$($_.Name) - $([math]::Round($_.Length/1KB, 2)) KB"
}

Write-Host ""
Write-Host "鉁?ZAP 鎵弿娴嬭瘯瀹屾垚锛? -ForegroundColor Green
Write-Host ""
Write-Host "鏌ョ湅鎶ュ憡锛?
Write-Host "  - 鍩虹嚎鎵弿: $ReportDir/baseline-report.html"
Write-Host "  - 瀹屾暣鎵弿: $ReportDir/full-report.html"
Write-Host ""
Write-Host "鍦ㄦ祻瑙堝櫒涓墦寮€鎶ュ憡锛?
Write-Host "  start $ReportDir\baseline-report.html" -ForegroundColor Cyan
