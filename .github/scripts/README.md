# CI/CD 鑴氭湰宸ュ叿闆?

鏈洰褰曞寘鍚敤浜?CI/CD 娴佺▼鐨勫悇绉嶈剼鏈拰宸ュ叿銆?

## 鑴氭湰鍒楄〃

### 1. smoke-tests.sh
**鐢ㄩ€?*锛氳繍琛屽熀鏈殑鍐掔儫娴嬭瘯锛岄獙璇佸簲鐢ㄧ▼搴忕殑鏍稿績鍔熻兘

**浣跨敤鏂规硶**锛?
```bash
./smoke-tests.sh <TARGET_URL>
```

**绀轰緥**锛?
```bash
./smoke-tests.sh http://localhost:8090
./smoke-tests.sh https://staging.example.com
```

### 2. test-zap.sh (Linux/Mac)
**鐢ㄩ€?*锛氬湪鏈湴杩愯 OWASP ZAP 瀹夊叏鎵弿娴嬭瘯

**浣跨敤鏂规硶**锛?
```bash
chmod +x test-zap.sh
./test-zap.sh [TARGET_URL]
```

**绀轰緥**锛?
```bash
./test-zap.sh http://localhost:8090
```

**杈撳嚭**锛?
- `zap-reports/baseline-report.html` - 鍩虹嚎鎵弿鎶ュ憡
- `zap-reports/full-report.html` - 瀹屾暣鎵弿鎶ュ憡

### 3. test-zap.ps1 (Windows)
**鐢ㄩ€?*锛氬湪 Windows 鐜涓嬭繍琛?OWASP ZAP 瀹夊叏鎵弿娴嬭瘯

**浣跨敤鏂规硶**锛?
```powershell
.\test-zap.ps1 -TargetUrl "http://localhost:8090"
```

**绀轰緥**锛?
```powershell
# 浣跨敤榛樿 URL
.\test-zap.ps1

# 鎸囧畾鑷畾涔?URL
.\test-zap.ps1 -TargetUrl "http://localhost:8090"
```

### 4. validate-yaml.py
**鐢ㄩ€?*锛氶獙璇?YAML 閰嶇疆鏂囦欢鐨勮娉曟纭€?

**浣跨敤鏂规硶**锛?
```bash
python validate-yaml.py
```

**楠岃瘉鐨勬枃浠?*锛?
- `.github/workflows/cicd-pipeline.yml`
- `.zap/zap-config.yaml`

## 鍓嶇疆瑕佹眰

### 鎵€鏈夎剼鏈?
- Git Bash锛圵indows锛夋垨 Bash shell锛圠inux/Mac锛?
- Docker锛堢敤浜庤繍琛?ZAP 鎵弿锛?

### test-zap.sh / test-zap.ps1
- Docker Desktop 宸插畨瑁呭苟杩愯
- 鐩爣搴旂敤绋嬪簭姝ｅ湪杩愯

### validate-yaml.py
- Python 3.6+
- PyYAML 搴擄細`pip install pyyaml`

## 甯歌浣跨敤鍦烘櫙

### 鍦烘櫙 1锛氶儴缃插墠楠岃瘉
```bash
# 1. 楠岃瘉閰嶇疆鏂囦欢
python .github/scripts/validate-yaml.py

# 2. 鍚姩搴旂敤
java -jar backend/target/EcoGo-*.jar &

# 3. 杩愯鍐掔儫娴嬭瘯
./.github/scripts/smoke-tests.sh http://localhost:8090

# 4. 杩愯瀹夊叏鎵弿
./.github/scripts/test-zap.sh http://localhost:8090
```

### 鍦烘櫙 2锛欳I/CD 娴佺▼璋冭瘯
```bash
# 楠岃瘉 YAML 璇硶
python .github/scripts/validate-yaml.py

# 鏌ョ湅璇︾粏閿欒淇℃伅
cat /path/to/error.log
```

### 鍦烘櫙 3锛氭湰鍦板畨鍏ㄦ祴璇?
```bash
# 鍚姩搴旂敤
java -jar backend/target/EcoGo-*.jar

# 鏂扮粓绔獥鍙ｈ繍琛?ZAP 鎵弿
./.github/scripts/test-zap.sh

# 鏌ョ湅鎶ュ憡
open zap-reports/baseline-report.html  # Mac
xdg-open zap-reports/baseline-report.html  # Linux
start zap-reports/baseline-report.html  # Windows
```

## 鏁呴殰鎺掗櫎

### 闂锛欴ocker 瀹瑰櫒鏃犳硶杩炴帴鍒颁富鏈?
**瑙ｅ喅鏂规**锛氫娇鐢?`--network="host"` 鍙傛暟锛堜粎闄?Linux锛?

**Windows/Mac**锛?
```bash
# 浣跨敤 host.docker.internal
docker run ... -t http://host.docker.internal:8090
```

### 闂锛歓AP 鎵弿鎶ュ憡鏈敓鎴?
**鍙兘鍘熷洜**锛?
1. 搴旂敤绋嬪簭鏈繍琛?
2. 缃戠粶杩炴帴闂
3. Docker 鍗锋寕杞藉け璐?

**妫€鏌ユ楠?*锛?
```bash
# 妫€鏌ュ簲鐢ㄦ槸鍚﹁繍琛?
curl http://localhost:8090/actuator/health

# 妫€鏌?Docker 鍗锋寕杞?
docker run -v $(pwd):/zap/wrk/:rw ... ls /zap/wrk

# 鎵嬪姩鍒涘缓鎶ュ憡鐩綍
mkdir -p zap-reports
```

### 闂锛歒AML 楠岃瘉澶辫触
**瑙ｅ喅鏂规**锛?
1. 妫€鏌ョ缉杩涳紙浣跨敤绌烘牸锛屼笉鐢ㄥ埗琛ㄧ锛?
2. 妫€鏌ョ壒娈婂瓧绗︼紙閬垮厤浣跨敤 emoji锛?
3. 楠岃瘉寮曞彿鍖归厤

## 璐＄尞鎸囧崡

娣诲姞鏂拌剼鏈椂锛岃閬靛惊浠ヤ笅瑙勮寖锛?

1. **鍛藉悕绾﹀畾**锛氫娇鐢ㄥ皬鍐欏瓧姣嶅拰杩炲瓧绗︼紙`script-name.sh`锛?
2. **鏂囨。**锛氬湪鏂囦欢椤堕儴娣诲姞鐢ㄩ€旇鏄?
3. **閿欒澶勭悊**锛氫娇鐢?`set -e` 骞舵彁渚涙湁鎰忎箟鐨勯敊璇秷鎭?
4. **鍙傛暟楠岃瘉**锛氶獙璇佸繀闇€鐨勫弬鏁?
5. **甯姪淇℃伅**锛氭敮鎸?`-h` 鎴?`--help` 鍙傛暟

**绀轰緥妯℃澘**锛?
```bash
#!/bin/bash
# Script Name: example-script.sh
# Description: Brief description of what this script does
# Usage: ./example-script.sh <arg1> <arg2>

set -e

# Help message
if [ "$1" == "-h" ] || [ "$1" == "--help" ]; then
    echo "Usage: $0 <arg1> <arg2>"
    echo "Description: ..."
    exit 0
fi

# Validate arguments
if [ -z "$1" ]; then
    echo "Error: arg1 is required"
    exit 1
fi

# Script logic
echo "Running script..."
```

## 鏇村淇℃伅

- [GitHub Actions 鏂囨。](https://docs.github.com/en/actions)
- [OWASP ZAP 鏂囨。](https://www.zaproxy.org/docs/)
- [Docker 鏂囨。](https://docs.docker.com/)
