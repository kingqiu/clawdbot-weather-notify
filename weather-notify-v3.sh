#!/bin/bash
#
# 每日天气穿搭推送 (完全重写版)
# 每天 21:00 主动推送深圳明天的天气和穿衣建议
#

set -e

# 配置
DEFAULT_CITY="深圳"
CHANNEL_ID="1466059128664490036"  # Discord 频道 ID
DATE=$(date +%Y-%m-%d)
TIME=$(date +%H:%M)
LOG_FILE="/root/clawd/logs/weather-notify.log"

# 日志函数
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

# 获取明天的日期
TOMORROW=$(date -d tomorrow +%Y-%m-%d)

# 生成穿衣建议
generate_outfit_advice() {
    local avg_temp="$1"
    local desc="$2"
    local chance_of_rain="$3"

    local temp_int=${avg_temp%.*}  # 去掉小数
    local rain_int=${chance_of_rain%.*}

    log "温度: $avg_temp, 降雨概率: $chance_of_rain%"

    # 根据温度生成建议
    local top=""
    local bottom=""
    local outer=""
    local accessories=""

    if [ -z "$temp_int" ] || [ "$temp_int" = "N/A" ] || [ "$temp_int" = "" ]; then
        temp_int=20  # 默认值
    fi

    if [ "$temp_int" -le 10 ]; then
        top="🧥 厚外套 / 羽绒服
🧣 围巾 + 手套"
        bottom="👖 厚长裤 / 加绒裤"
        outer="❄️ 厚羽绒服"
        accessories="🧤 手套、围巾、帽子"
    elif [ "$temp_int" -le 18 ]; then
        top="🧶 薄毛衣 / 针织衫
👕 长袖衬衫"
        bottom="👖 长裤 / 牛仔裤"
        outer="🧥 轻薄羽绒服 / 风衣"
        accessories="☂️ 可能需要雨具"
    elif [ "$temp_int" -le 25 ]; then
        top="👕 长袖 / 薄卫衣
👚 T恤 + 外套"
        bottom="👖 长裤 / 休闲裤"
        outer="🧥 轻薄开衫（早晚穿）"
        accessories="💼 舒适即可"
    else
        top="👕 短袖 / 薄衫
👗 透气连衣裙"
        bottom="🩳 短裤 / 休闲裤"
        outer="❌ 不需要外套"
        accessories="🕶️ 防晒必备"
    fi

    # 根据天气状况调整
    if [[ "$desc" == *"rain"* ]] || [[ "$desc" == *"Rain"* ]] || [ "${rain_int:-0}" -ge 50 ]; then
        accessories="$accessories
☔ 雨伞必带！"
        outer="🧥 防水外套 / 雨衣"
    fi

    echo "$top|$bottom|$outer|$accessories"
}

# 生成小红书风格消息
generate_message() {
    local city="$1"
    local date="$2"
    local max_temp="$3"
    local min_temp="$4"
    local avg_temp="$5"
    local desc="$6"
    local chance_of_rain="$7"
    local humidity="$8"

    # 生成穿衣建议
    local advice=$(generate_outfit_advice "$avg_temp" "$desc" "$chance_of_rain")
    local top=$(echo "$advice" | cut -d'|' -f1)
    local bottom=$(echo "$advice" | cut -d'|' -f2)
    local outer=$(echo "$advice" | cut -d'|' -f3)
    local accessories=$(echo "$advice" | cut -d'|' -f4)

    # 降雨提示
    local rain_int=${chance_of_rain%.*}
    local rain_tip=""
    if [ "${rain_int:-0}" -ge 50 ]; then
        rain_tip="记得带伞！"
    else
        rain_tip="天气还不错"
    fi

    # 温度提示
    local temp_int=${avg_temp%.*}
    local temp_tip=""
    if [ -n "$temp_int" ] && [ "$temp_int" != "N/A" ] && [ "$temp_int" -le 18 ] 2>/dev/null; then
        temp_tip="早晚有点凉"
    else
        temp_tip="温度适宜"
    fi

    # 生成消息
    cat << EOF

# 🌤️ $city 明日天气穿搭指南

## 📅 $date

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

### ☁️ 天气概览

📍 **$city** | 🌡️ **$min_temp°C - $max_temp°C** | 💧 **降雨概率 $chance_of_rain%**

☁️ $desc | 💨 湿度 $humidity% | 🌬️ 风速适中

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

## 👗 今日穿搭 OOTD

### ✨ 上装

$top

### ✨ 下装

$bottom

### ✨ 外搭

$outer

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

## ☂️ 必备单品

$accessories

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

## 💡 贴心小提示

🌧️ 降雨概率 $chance_of_rain%，$rain_tip

🌡️ 平均温度 $avg_temp°C，$temp_tip

🧅 建议洋葱式穿搭，室内外温差调节自如

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

---

**💬 需要查询其他城市的天气吗？回复城市名即可！**

#天气穿搭 #每日天气 #深圳 #OOTD

EOF
}

# 主函数
main() {
    log "开始生成每日天气推送..."

    # 获取天气JSON
    weather_json=$(curl -s "wttr.in/Shenzhen?format=j1" 2>/dev/null)

    if [ -z "$weather_json" ]; then
        log "错误：无法获取天气数据"
        # 使用简化版本
        message="

# 🌤️ 深圳明日天气预报

## 📅 $TOMORROW

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

### ☁️ 天气概览

📍 **深圳** | 🌡️ **温度适中**

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

**💬 需要查询其他城市的天气吗？回复城市名即可！**

"
    else
        log "成功获取天气数据，解析中..."

        # 保存原始JSON用于调试
        echo "$weather_json" > "/tmp/weather_debug_${DATE}.json"

        # 使用Python解析JSON（更可靠）
        # 创建临时Python脚本
        cat > /tmp/weather_parse.py << 'PYTHON_SCRIPT'
import json
import sys

try:
    data = json.load(sys.stdin)

    # 获取实际数据（wttr.in API 返回的数据在 'data' 键下）
    actual_data = data.get('data', {})

    # 获取明天的天气
    if len(actual_data.get('weather', [])) > 1:
        tomorrow = actual_data['weather'][1]
        date = tomorrow.get('date', 'N/A')

        # 获取温度
        max_temp = tomorrow.get('maxtempC', 'N/A')
        min_temp = tomorrow.get('mintempC', 'N/A')
        avg_temp = tomorrow.get('avgtempC', 'N/A')

        # 获取中午12点的天气描述
        hourly = tomorrow.get('hourly', [])
        desc = "未知"
        chance_of_rain = "0"
        humidity = "0"

        for h in hourly:
            if h.get('time') == '1200':
                desc = h.get('weatherDesc', [{}])[0].get('value', '未知')
                chance_of_rain = h.get('chanceofrain', '0')
                humidity = h.get('humidity', '0')
                break

        print(f"{date} {max_temp} {min_temp} {avg_temp} {desc} {chance_of_rain} {humidity}")
    else:
        print("N/A N/A N/A N/A 未知 0 0")
except Exception as e:
    print(f"N/A N/A N/A N/A 错误 0 0")
    sys.exit(1)
PYTHON_SCRIPT

        # 执行Python脚本并读取结果
        read -r date max_temp min_temp avg_temp desc chance_of_rain humidity <<< "$(echo "$weather_json" | python3 /tmp/weather_parse.py)"

        if [ "$date" = "N/A" ]; then
            log "警告：无法解析天气数据，使用备用方案"
            message="

# 🌤️ 深圳明日天气预报

## 📅 $TOMORROW

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

### ☁️ 天气概览

📍 **深圳** | 🌡️ **数据解析失败**

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

**💬 需要查询其他城市的天气吗？回复城市名即可！**

"
        else
            log "天气数据解析成功：$date, $min_temp-$max_temp°C, $desc"

            # 生成消息
            message=$(generate_message "$DEFAULT_CITY" "$date" "$max_temp" "$min_temp" "$avg_temp" "$desc" "$chance_of_rain" "$humidity")
        fi
    fi

    # 保存到文件
    echo "$message" > "/tmp/weather_notify_${DATE}.txt"

    log "天气推送消息已生成"

    # 推送到 Discord 频道
    log "推送到 Discord 频道 $CHANNEL_ID..."

    # 使用 clawdbot message 命令发送
    /usr/bin/clawdbot message send --channel discord --target "$CHANNEL_ID" --message "$message" 2>&1 || true

    log "推送完成！"

    # 记录到每日 memory
    echo "[$DATE $TIME] 天气推送已发送" >> "/root/clawd/memory/$(date +%Y-%m-%d).md" 2>&1 || true

    log "所有操作完成"
}

main "$@"
