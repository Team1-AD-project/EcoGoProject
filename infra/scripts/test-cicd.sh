#!/bin/bash

# EcoGo CI/CD 瀹屾暣娴嬭瘯鑴氭湰
# 杩欎釜鑴氭湰浼氭寜椤哄簭鎵ц鎵€鏈夋祴璇?

set -e

# 棰滆壊瀹氫箟
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# 璁℃暟鍣?
TESTS_PASSED=0
TESTS_FAILED=0

# 杈呭姪鍑芥暟
print_header() {
    echo -e "\n${BLUE}鈺斺晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晽${NC}"
    echo -e "${BLUE}鈺?$1${NC}"
    echo -e "${BLUE}鈺氣晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨暆${NC}\n"
}

print_test() {
    echo -e "${BLUE}鈫?{NC} $1"
}

print_pass() {
    echo -e "${GREEN}鉁?{NC} $1"
    ((TESTS_PASSED++))
}

print_fail() {
    echo -e "${RED}鉁?{NC} $1"
    ((TESTS_FAILED++))
}

print_warning() {
    echo -e "${YELLOW}鈿?{NC} $1"
}

print_info() {
    echo -e "${BLUE}鈩?{NC} $1"
}

# 娴嬭瘯1: 鐜楠岃瘉
test_environment() {
    print_header "娴嬭瘯1: 鐜楠岃瘉"

    print_test "妫€鏌ava..."
    if command -v java >/dev/null 2>&1; then
        VERSION=$(java -version 2>&1 | grep version | cut -d'"' -f2)
        print_pass "Java鍙敤: $VERSION"
    else
        print_fail "Java鏈壘鍒?
        return 1
    fi

    print_test "妫€鏌aven..."
    if command -v mvn >/dev/null 2>&1; then
        print_pass "Maven鍙敤"
    else
        print_fail "Maven鏈壘鍒?
        return 1
    fi

    print_test "妫€鏌ocker..."
    if command -v docker >/dev/null 2>&1; then
        print_pass "Docker鍙敤"
    else
        print_fail "Docker鏈壘鍒?
        return 1
    fi

    print_test "妫€鏌ocker daemon..."
    if docker ps >/dev/null 2>&1; then
        print_pass "Docker daemon杩愯涓?
    else
        print_fail "Docker daemon鏈惎鍔?
        return 1
    fi
}

# 娴嬭瘯2: 閰嶇疆鏂囦欢楠岃瘉
test_configuration_files() {
    print_header "娴嬭瘯2: 閰嶇疆鏂囦欢楠岃瘉"

    REQUIRED_FILES=(
        ".github/workflows/cicd-pipeline.yml"
        "backend/Dockerfile"
        "backend/pom.xml"
        "backend/sonar-project.properties"
        "infra/terraform/main.tf"
        "infra/ansible/deploy.yml"
        "infra/monitoring/docker-compose.yml"
        "infra/scripts/local-deploy.sh"
    )

    for file in "${REQUIRED_FILES[@]}"; do
        print_test "妫€鏌?$file..."
        if [[ -f "$file" ]]; then
            print_pass "$file 瀛樺湪"
        else
            print_fail "$file 涓嶅瓨鍦?
        fi
    done
}

# 娴嬭瘯3: LINT妫€鏌?
test_lint() {
    print_header "娴嬭瘯3: LINT妫€鏌?(Checkstyle)"
    print_info "杩欏彲鑳介渶瑕?-3鍒嗛挓..."

    if mvn -f backend/pom.xml checkstyle:check -q 2>/dev/null; then
        print_pass "Checkstyle妫€鏌ラ€氳繃"
    else
        print_warning "Checkstyle鍙戠幇闂(鏌ョ湅: mvn -f backend/pom.xml checkstyle:checkstyle)"
    fi
}

# 娴嬭瘯4: 鏋勫缓娴嬭瘯
test_build() {
    print_header "娴嬭瘯4: 搴旂敤鏋勫缓"
    print_info "杩欏彲鑳介渶瑕?-5鍒嗛挓..."

    if mvn -f backend/pom.xml clean package -DskipTests -q 2>/dev/null; then
        print_pass "搴旂敤鏋勫缓鎴愬姛"

        if [[ -f "backend/target/EcoGo-0.0.1-SNAPSHOT.jar" ]]; then
            print_pass "JAR鏂囦欢鐢熸垚鎴愬姛"
        fi
    else
        print_fail "搴旂敤鏋勫缓澶辫触"
        return 1
    fi
}

# 娴嬭瘯5: Docker闀滃儚鏋勫缓
test_docker_build() {
    print_header "娴嬭瘯5: Docker闀滃儚鏋勫缓"
    print_info "杩欏彲鑳介渶瑕?-3鍒嗛挓..."

    if docker build -t ecogo:cicd-test backend -q 2>/dev/null; then
        print_pass "Docker闀滃儚鏋勫缓鎴愬姛"

        IMAGE_ID=$(docker images ecogo:cicd-test -q)
        SIZE=$(docker images ecogo:cicd-test --format "{{.Size}}")
        print_info "闀滃儚ID: $IMAGE_ID, 澶у皬: $SIZE"
    else
        print_fail "Docker闀滃儚鏋勫缓澶辫触"
        return 1
    fi
}

# 娴嬭瘯6: 鐩戞帶鏍堝惎鍔?
test_monitoring_stack() {
    print_header "娴嬭瘯6: 鐩戞帶鏍堝惎鍔?
    print_info "杩欏彲鑳介渶瑕?-2鍒嗛挓..."

    cd infra/monitoring

    if docker-compose up -d 2>&1 | grep -q "done"; then
        print_pass "鐩戞帶鏍堝惎鍔ㄦ垚鍔?

        print_test "绛夊緟鏈嶅姟鍚姩..."
        sleep 15

        print_test "妫€鏌ongoDB..."
        if docker exec ecogo-mongodb mongosh --eval "db.adminCommand('ping')" >/dev/null 2>&1; then
            print_pass "MongoDB杩愯涓?
        else
            print_warning "MongoDB鏈氨缁?
        fi

        print_test "妫€鏌rometheus..."
        if curl -s http://localhost:9090/-/healthy >/dev/null 2>&1; then
            print_pass "Prometheus杩愯涓?
        else
            print_warning "Prometheus鏈氨缁?
        fi

        print_test "妫€鏌rafana..."
        if curl -s http://localhost:3000/api/health >/dev/null 2>&1; then
            print_pass "Grafana杩愯涓?
        else
            print_warning "Grafana鏈氨缁?
        fi
    else
        print_fail "鐩戞帶鏍堝惎鍔ㄥけ璐?
    fi

    cd ../..
}

# 娴嬭瘯7: 搴旂敤鍚姩
test_app_startup() {
    print_header "娴嬭瘯7: 搴旂敤鍚姩娴嬭瘯"
    print_info "杩欏彲鑳介渶瑕?-2鍒嗛挓..."

    print_test "鍚姩搴旂敤瀹瑰櫒..."

    # 鍋滄鏃у鍣?
    docker stop ecogo-cicd-test 2>/dev/null || true
    docker rm ecogo-cicd-test 2>/dev/null || true

    if docker run -d \
        --name ecogo-cicd-test \
        --network monitoring_ecogo-monitoring \
        -p 8091:8090 \
        -e SPRING_DATA_MONGODB_URI=mongodb://ecogo-mongodb:27017/EcoGo \
        -e SPRING_PROFILES_ACTIVE=test \
        ecogo:cicd-test >/dev/null 2>&1; then

        print_pass "搴旂敤瀹瑰櫒鍚姩鎴愬姛"

        print_test "绛夊緟搴旂敤鍚姩..."
        sleep 20

        print_test "妫€鏌ュ仴搴风姸鎬?.."
        for i in {1..10}; do
            if curl -s http://localhost:8091/actuator/health >/dev/null 2>&1; then
                HEALTH=$(curl -s http://localhost:8091/actuator/health | grep -o '"status":"[^"]*"' | cut -d'"' -f4)
                if [[ "$HEALTH" = "UP" ]]; then
                    print_pass "搴旂敤鍋ュ悍鐘舵€? $HEALTH"
                    return 0
                fi
            fi
            echo "  绛夊緟涓?.. ($i/10)"
            sleep 2
        done

        print_warning "搴旂敤鏈畬鍏ㄥ惎鍔紝浣嗗鍣ㄥ湪杩愯"
    else
        print_fail "搴旂敤鍚姩澶辫触"
        return 1
    fi
}

# 娴嬭瘯8: API娴嬭瘯
test_api_endpoints() {
    print_header "娴嬭瘯8: API绔偣娴嬭瘯"

    print_test "娴嬭瘯 /actuator/health..."
    if curl -s http://localhost:8091/actuator/health | grep -q "UP"; then
        print_pass "Health绔偣姝ｅ父"
    else
        print_warning "Health绔偣鍝嶅簲寮傚父"
    fi

    print_test "娴嬭瘯 /actuator/info..."
    if curl -s http://localhost:8091/actuator/info >/dev/null 2>&1; then
        print_pass "Info绔偣鍙闂?
    else
        print_warning "Info绔偣涓嶅彲璁块棶"
    fi

    print_test "娴嬭瘯 /actuator/prometheus..."
    if curl -s http://localhost:8091/actuator/prometheus >/dev/null 2>&1; then
        METRICS=$(curl -s http://localhost:8091/actuator/prometheus | wc -l)
        print_pass "Prometheus绔偣鍙闂?($METRICS琛屾寚鏍?"
    else
        print_warning "Prometheus绔偣涓嶅彲璁块棶"
    fi
}

# 娓呯悊
cleanup() {
    print_header "娓呯悊璧勬簮"

    print_test "鍋滄娴嬭瘯搴旂敤..."
    docker stop ecogo-cicd-test 2>/dev/null || true
    docker rm ecogo-cicd-test 2>/dev/null || true
    print_pass "搴旂敤宸插仠姝?

    print_test "娓呯悊娴嬭瘯闀滃儚..."
    docker rmi ecogo:cicd-test 2>/dev/null || true
    print_pass "闀滃儚宸叉竻鐞?

    print_info "鐩戞帶鏍堝凡淇濈暀锛坈d infra/monitoring && docker-compose down 鍙仠姝級"
}

# 涓诲嚱鏁?
main() {
    echo -e "${GREEN}鈺斺晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晽${NC}"
    echo -e "${GREEN}鈺?  EcoGo CI/CD 瀹屾暣娴嬭瘯濂椾欢              鈺?{NC}"
    echo -e "${GREEN}鈺氣晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨晲鈺愨暆${NC}"

    test_environment || exit 1
    test_configuration_files
    test_lint || print_warning "LINT妫€鏌ユ湭閫氳繃锛岀户缁叾浠栨祴璇?.."
    test_build || exit 1
    test_docker_build || exit 1
    test_monitoring_stack
    test_app_startup || print_warning "搴旂敤鍚姩鏈夐棶棰?
    test_api_endpoints

    cleanup

    # 鏄剧ず鎬荤粨
    print_header "娴嬭瘯鎬荤粨"
    echo -e "${GREEN}閫氳繃: $TESTS_PASSED${NC}"
    echo -e "${RED}澶辫触: $TESTS_FAILED${NC}"

    if [[ $TESTS_FAILED -eq 0 ]]; then
        echo -e "\n${GREEN}鉁?鎵€鏈夊叧閿祴璇曢€氳繃锛?{NC}"
        echo -e "${GREEN}鉁?鍙互瀹夊叏鍦版帹閫佸埌GitHub${NC}"
        return 0
    else
        echo -e "\n${RED}鉁?鏌愪簺娴嬭瘯澶辫触锛岃妫€鏌ヤ笂闈㈢殑杈撳嚭${NC}"
        return 1
    fi
}

# 杩愯
main "$@"
