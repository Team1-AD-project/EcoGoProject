#!/bin/bash
# OWASP ZAP 鏈湴娴嬭瘯鑴氭湰
# 鐢ㄤ簬鍦ㄦ湰鍦扮幆澧冩祴璇?ZAP 鎵弿閰嶇疆

set -e

echo "========================================="
echo "OWASP ZAP DAST 鏈湴娴嬭瘯"
echo "========================================="

# 閰嶇疆鍙橀噺
TARGET_URL="${1:-http://localhost:8090}"
REPORT_DIR="./zap-reports"

echo "鐩爣 URL: $TARGET_URL"
echo "鎶ュ憡鐩綍: $REPORT_DIR"

# 鍒涘缓鎶ュ憡鐩綍
mkdir -p "$REPORT_DIR"

# 姝ラ 1: 妫€鏌ョ洰鏍囧簲鐢ㄦ槸鍚﹁繍琛?
echo ""
echo "姝ラ 1/4: 妫€鏌ョ洰鏍囧簲鐢?.."
if curl -sf "$TARGET_URL/actuator/health" > /dev/null; then
    echo "鉁?搴旂敤姝ｅ湪杩愯"
else
    echo "鉁?搴旂敤鏈繍琛屾垨涓嶅彲杈?
    echo "璇峰厛鍚姩搴旂敤锛歫ava -jar backend/target/EcoGo-*.jar"
    exit 1
fi

# 姝ラ 2: 杩愯 ZAP 鍩虹嚎鎵弿
echo ""
echo "姝ラ 2/4: 杩愯 ZAP 鍩虹嚎鎵弿..."
docker run --rm --network="host" -v "$(pwd):/zap/wrk/:rw" \
    -t zaproxy/zap-stable zap-baseline.py \
    -t "$TARGET_URL" \
    -g gen.conf \
    -r "$REPORT_DIR/baseline-report.html" \
    -w "$REPORT_DIR/baseline-report.md" \
    -J "$REPORT_DIR/baseline-report.json" || echo "鍩虹嚎鎵弿瀹屾垚锛堝彲鑳芥湁鍛婅锛?

# 姝ラ 3: 杩愯 ZAP 瀹屾暣鎵弿锛堜娇鐢ㄩ厤缃枃浠讹級
echo ""
echo "姝ラ 3/4: 杩愯 ZAP 瀹屾暣鎵弿..."
if  [[ -f ".zap/zap-config.yaml" ]]; then
    docker run --rm --network="host" -v "$(pwd):/zap/wrk/:rw" \
        -t zaproxy/zap-stable zap-full-scan.py \
        -t "$TARGET_URL" \
        -c .zap/zap-config.yaml \
        -r "$REPORT_DIR/full-report.html" \
        -w "$REPORT_DIR/full-report.md" \
        -J "$REPORT_DIR/full-report.json" || echo "瀹屾暣鎵弿瀹屾垚锛堝彲鑳芥湁鍛婅锛?
else
    echo "鈿?鏈壘鍒?.zap/zap-config.yaml锛岃烦杩囧畬鏁存壂鎻?
fi

# 姝ラ 4: 鐢熸垚鎶ュ憡鎽樿
echo ""
echo "姝ラ 4/4: 鐢熸垚鎶ュ憡鎽樿..."
echo "========================================="
echo "鎵弿鎶ュ憡宸茬敓鎴?
echo "========================================="
ls -lh "$REPORT_DIR"/*.html 2>/dev/null || echo "鏈壘鍒?HTML 鎶ュ憡"
ls -lh "$REPORT_DIR"/*.md 2>/dev/null || echo "鏈壘鍒?Markdown 鎶ュ憡"
ls -lh "$REPORT_DIR"/*.json 2>/dev/null || echo "鏈壘鍒?JSON 鎶ュ憡"

echo ""
echo "鉁?ZAP 鎵弿娴嬭瘯瀹屾垚锛?
echo ""
echo "鏌ョ湅鎶ュ憡锛?
echo "  - 鍩虹嚎鎵弿: $REPORT_DIR/baseline-report.html"
echo "  - 瀹屾暣鎵弿: $REPORT_DIR/full-report.html"
echo ""
echo "鍦ㄦ祻瑙堝櫒涓墦寮€鎶ュ憡锛?
if [[ "$OSTYPE" == "darwin"* ]]; then
    echo "  open $REPORT_DIR/baseline-report.html"
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    echo "  xdg-open $REPORT_DIR/baseline-report.html"
elif [[ "$OSTYPE" == "msys" || "$OSTYPE" == "cygwin" ]]; then
    echo "  start $REPORT_DIR/baseline-report.html"
fi
