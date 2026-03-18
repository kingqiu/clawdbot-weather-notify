#!/bin/bash
#
# 查询指定城市的天气和穿搭建议
# 用于在每日推送后，用户想查询其他城市
#

CITY_NAME="$1"

if [ -z "$CITY_NAME" ]; then
    echo "使用方法: $0 <城市名>"
    echo "示例: $0 北京"
    exit 1
fi

# 城市名映射（中文 -> 英文）
declare -A CITY_MAP
CITY_MAP=(["北京"]="Beijing" ["上海"]="Shanghai" ["广州"]="Guangzhou" ["深圳"]="Shenzhen" ["杭州"]="Hangzhou" ["成都"]="Chengdu" ["重庆"]="Chongqing" ["武汉"]="Wuhan" ["西安"]="Xian" ["南京"]="Nanjing" ["苏州"]="Suzhou" ["天津"]="Tianjin" ["青岛"]="Qingdao" ["大连"]="Dalian" ["厦门"]="Xiamen" ["长沙"]="Changsha" ["郑州"]="Zhengzhou")

# 查找城市英文名
CITY_EN="${CITY_MAP[$CITY_NAME]}"

# 如果映射表中没有，直接使用拼音或原名称
if [ -z "$CITY_EN" ]; then
    CITY_EN="$CITY_NAME"
fi

echo "正在查询 $CITY_NAME ($CITY_EN) 的天气..."

# 调用天气查询逻辑
DATE=$(date +%Y-%m-%d)
weather_data=$(curl -s "wttr.in/${CITY_EN}?0&format=j1" 2>/dev/null)

if [ -z "$weather_data" ]; then
    echo "❌ 查询失败，请检查城市名称是否正确"
    exit 1
fi

# 提取天气信息
date=$(echo "$weather_data" | python3 -c "
import json, sys
data = json.load(sys.stdin)
if len(data['weather']) > 1:
    print(data['weather'][1]['date'])
else:
    print('未知')
" 2>/dev/null)

max_temp=$(echo "$weather_data" | python3 -c "
import json, sys
data = json.load(sys.stdin)
if len(data['weather']) > 1:
    print(data['weather'][1]['maxtempC'])
else:
    print('N/A')
" 2>/dev/null)

min_temp=$(echo "$weather_data" | python3 -c "
import json, sys
data = json.load(sys.stdin)
if len(data['weather']) > 1:
    print(data['weather'][1]['mintempC'])
else:
    print('N/A')
" 2>/dev/null)

avg_temp=$(echo "$weather_data" | python3 -c "
import json, sys
data = json.load(sys.stdin)
if len(data['weather']) > 1:
    print(data['weather'][1]['avgtempC'])
else:
    print('N/A')
" 2>/dev/null)

desc=$(echo "$weather_data" | python3 -c "
import json, sys
data = json.load(sys.stdin)
if len(data['weather']) > 1:
    hourly = data['weather'][1]['hourly']
    noon = [h for h in hourly if h['time'] == '900'][0] if len(hourly) > 0 else hourly[0]
    print(noon['weatherDesc'][0]['value'])
else:
    print('未知')
" 2>/dev/null)

chance_of_rain=$(echo "$weather_data" | python3 -c "
import json, sys
data = json.load(sys.stdin)
if len(data['weather']) > 1:
    hourly = data['weather'][1]['hourly']
    noon = [h for h in hourly if h['time'] == '900'][0] if len(hourly) > 0 else hourly[0]
    print(noon['chanceofrain'])
else:
    print('0')
" 2>/dev/null)

humidity=$(echo "$weather_data" | python3 -c "
import json, sys
data = json.load(sys.stdin)
if len(data['weather']) > 1:
    hourly = data['weather'][1]['hourly']
    noon = [h for h in hourly if h['time'] == '900'][0] if len(hourly) > 0 else hourly[0]
    print(noon['humidity'])
else:
    print('0')
" 2>/dev/null)

# 生成简单的天气报告
cat << EOF

🌤️ $CITY_NAME 明日天气（$date）

━━━━━━━━━━━━━━━━━━━━━━━━━

📍 **$CITY_NAME** | 🌡️ **$min_temp°C - $max_temp°C** | 💧 **降雨概率 $chance_of_rain%**

☁️ $desc | 💨 湿度 $humidity%

━━━━━━━━━━━━━━━━━━━━━━━━━

💬 还需要查询其他城市吗？回复城市名即可！

EOF
