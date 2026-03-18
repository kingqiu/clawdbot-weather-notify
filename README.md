# Clawdbot 天气推送脚本 🌤️

自动推送每日天气预报和穿衣建议到 Discord 频道的 Bash 脚本集合。

## ✨ 功能特性

- **自动推送** - 每天定时推送明天天气（默认 21:00）
- **智能穿搭建议** - 根据温度和天气自动生成穿衣建议
- **小红书风格** - 精美的 Markdown 格式卡片
- **城市查询** - 支持回复城市名查询其他城市天气
- **多城市支持** - 可配置多个城市的推送任务

## 📋 包含脚本

| 脚本 | 功能 |
|------|------|
| `weather-notify-v3.sh` | 主推送脚本（每天 21:00 推送深圳明天天气） |
| `weather-query-city.sh` | 城市查询脚本（查询任意城市天气） |
| `cron-manager.sh` | Cron 任务管理工具（简化定时任务配置） |

## 🚀 快速开始

### 前置要求

- ✅ Clawdbot 已安装并配置 Discord 通道
- ✅ Bash 4.0+
- ✅ curl 和 Python 3

### 安装步骤

#### 1. 克隆仓库

```bash
git clone https://github.com/kingqiu/clawdbot-weather-notify.git ~/clawd/scripts/weather-notify
cd ~/clawd/scripts/weather-notify
```

#### 2. 修改配置

编辑 `weather-notify-v3.sh`：

```bash
vim weather-notify-v3.sh
```

修改以下配置项：

```bash
DEFAULT_CITY="深圳"              # 默认城市
CHANNEL_ID="你的Discord频道ID"    # Discord 频道 ID
LOG_FILE="~/clawd/logs/weather-notify.log"  # 日志路径
```

**获取 Discord 频道 ID：**
1. 打开 Discord
2. 设置 → 高级 → 开启**开发者模式**
3. 右键点击频道 → **复制频道 ID**

#### 3. 设置执行权限

```bash
chmod +x weather-notify-v3.sh
chmod +x weather-query-city.sh
chmod +x cron-manager.sh
```

#### 4. 创建日志目录

```bash
mkdir -p ~/clawd/logs
```

#### 5. 手动测试

```bash
./weather-notify-v3.sh
```

如果成功，你应该能在 Discord 频道看到天气推送消息。

#### 6. 添加定时任务

**方式 A：使用 cron-manager.sh（推荐）**

```bash
./cron-manager.sh add \
  --command "~/clawd/scripts/weather-notify/weather-notify-v3.sh" \
  --schedule "0 21 * * *" \
  --comment "weather-notify"
```

**方式 B：手动添加 crontab**

```bash
crontab -e
# 添加以下行
0 21 * * * ~/clawd/scripts/weather-notify/weather-notify-v3.sh # weather-notify
```

#### 7. 验证安装

```bash
# 查看 crontab
crontab -l | grep weather

# 查看日志
tail -f ~/clawd/logs/weather-notify.log
```

## 📖 使用说明

### 自动推送（每日 21:00）

每天 21:00 自动推送明天天气和穿衣建议到 Discord。

### 查询其他城市

```bash
./weather-query-city.sh "上海"
./weather-query-city.sh "北京"
./weather-query-city.sh "Tokyo"
```

### 修改推送时间

编辑 crontab：

```bash
crontab -e
# 修改时间，例如改为 20:00
0 20 * * * ~/clawd/scripts/weather-notify/weather-notify-v3.sh
```

### 添加多个城市推送

```bash
# 复制脚本
cp weather-notify-v3.sh weather-notify-shanghai.sh

# 修改配置
vim weather-notify-shanghai.sh
# DEFAULT_CITY="上海"
# CHANNEL_ID="上海的频道ID"

# 添加定时任务
crontab -e
# 添加
0 21 * * * ~/clawd/scripts/weather-notify/weather-notify-shanghai.sh
```

## 🔧 故障排查

### 问题 1：没有收到消息

**检查清单：**
```bash
# 1. 检查脚本权限
ls -l weather-notify-v3.sh

# 2. 检查日志
cat ~/clawd/logs/weather-notify.log

# 3. 手动运行脚本
./weather-notify-v3.sh
```

### 问题 2：clawdbot 命令不存在

**解决：**
```bash
# 确保 clawdbot 在 PATH 中
which clawdbot

# 如果不在，添加软链接
sudo ln -s /usr/bin/clawdbot /usr/local/bin/clawdbot
```

### 问题 3：天气 API 失败

**测试 API：**
```bash
curl -s "wttr.in/Shenzhen?format=j1" | python3 -m json.tool
```

### 问题 4：Crontab 没有执行

**检查日志：**
```bash
# Ubuntu/Debian
sudo tail -f /var/log/syslog | grep CRON

# CentOS/RHEL
sudo tail -f /var/log/cron
```

## 📦 依赖说明

- **wttr.in** - 免费天气 API（无需 API key）
- **Clawdbot** - Discord 消息推送
- **Python 3** - JSON 数据解析
- **curl** - HTTP 请求

## 📝 配置说明

### weather-notify-v3.sh 配置项

| 配置项 | 说明 | 示例 |
|--------|------|------|
| `DEFAULT_CITY` | 默认城市 | `"深圳"` |
| `CHANNEL_ID` | Discord 频道 ID | `"1466059128664490036"` |
| `LOG_FILE` | 日志文件路径 | `"~/clawd/logs/weather-notify.log"` |

### 天气数据来源

脚本使用 [wttr.in](https://wttr.in) 免费天气 API：
- 无需注册
- 无需 API key
- 支持全球城市
- 数据来源：WeatherAPI.com

## 🎯 穿搭建议逻辑

| 平均温度 | 上装 | 下装 | 外搭 | 配件 |
|----------|------|------|------|------|
| ≤10°C | 厚外套/羽绒服 | 厚长裤/加绒裤 | 厚羽绒服 | 围巾、手套、帽子 |
| 11-18°C | 薄毛衣/针织衫 | 长裤/牛仔裤 | 轻薄羽绒服/风衣 | 可能需要雨具 |
| 19-25°C | 长袖/薄卫衣 | 长裤/休闲裤 | 轻薄开衫 | 舒适即可 |
| >25°C | 短袖/薄衫 | 短裤/休闲裤 | 不需要 | 防晒必备 |

## 📄 许可证

MIT License - 自由使用、修改和分发

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！

## 📮 联系方式

- GitHub: [@kingqiu](https://github.com/kingqiu)
- Discord: 克克老板

## 🌟 Star History

如果这个项目对你有帮助，请给个 Star ⭐

---

**Made with ❤️ for Clawdbot Community**
