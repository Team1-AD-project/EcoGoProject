#!/bin/bash

# 绠€鍖栫増娴嬭瘯鑴氭湰 - Windows鍙嬪ソ

echo "=========================================="
echo "EcoGo 蹇€熸祴璇?
echo "=========================================="
echo ""

# 1. 鏋勫缓搴旂敤 (run from repo root)
echo "[1/5] 鏋勫缓搴旂敤..."
( cd backend && ./mvnw clean package -DskipTests )
if [[ $? -eq 0 ]]; then
    echo "鉁?搴旂敤鏋勫缓鎴愬姛"
else
    echo "鉁?搴旂敤鏋勫缓澶辫触"
    exit 1
fi
echo ""

# 2. 鏋勫缓Docker闀滃儚
echo "[2/5] 鏋勫缓Docker闀滃儚..."
docker build -t ecogo:test backend -q
if [[ $? -eq 0 ]]; then
    echo "鉁?Docker闀滃儚鏋勫缓鎴愬姛"
else
    echo "鉁?Docker闀滃儚鏋勫缓澶辫触"
    exit 1
fi
echo ""

# 3. 鍚姩鐩戞帶鏍?
echo "[3/5] 鍚姩鐩戞帶鏍?.."
( cd infra/monitoring && docker-compose up -d )
echo "绛夊緟鏈嶅姟鍚姩..."
sleep 20
echo "鉁?鐩戞帶鏍堝凡鍚姩"
echo ""

# 4. 鍚姩搴旂敤
echo "[4/5] 鍚姩搴旂敤..."
docker stop ecogo-test 2>/dev/null || true
docker rm ecogo-test 2>/dev/null || true

docker run -d \
  --name ecogo-test \
  --network monitoring_ecogo-monitoring \
  -p 8091:8090 \
  -e SPRING_DATA_MONGODB_URI=mongodb://ecogo-mongodb:27017/EcoGo \
  -e SPRING_PROFILES_ACTIVE=test \
  ecogo:test

echo "绛夊緟搴旂敤鍚姩..."
sleep 25
echo "鉁?搴旂敤宸插惎鍔?
echo ""

# 5. 娴嬭瘯绔偣
echo "[5/5] 娴嬭瘯API绔偣..."
HEALTH=$(curl -s http://localhost:8091/actuator/health)
if echo "$HEALTH" | grep -q "UP"; then
    echo "鉁?鍋ュ悍妫€鏌? UP"
else
    echo "鈿?鍋ュ悍妫€鏌? $HEALTH"
fi

METRICS=$(curl -s http://localhost:8091/actuator/prometheus | wc -l)
if [[ $METRICS -gt 10 ]]; then
    echo "鉁?Prometheus鎸囨爣: $METRICS 琛?
else
    echo "鈿?Prometheus鎸囨爣寮傚父"
fi
echo ""

# 瀹屾垚
echo "=========================================="
echo "娴嬭瘯瀹屾垚锛?
echo "=========================================="
echo ""
echo "璁块棶鍦板潃锛?
echo "- 搴旂敤鍋ュ悍: http://localhost:8091/actuator/health"
echo "- Prometheus: http://localhost:9090"
echo "- Grafana: http://localhost:3000 (admin/admin)"
echo ""
echo "鏌ョ湅鏃ュ織锛?
echo "  docker logs ecogo-test"
echo ""
echo "娓呯悊璧勬簮锛?
echo "  docker stop ecogo-test && docker rm ecogo-test"
echo "  ( cd infra/monitoring && docker-compose down )"
