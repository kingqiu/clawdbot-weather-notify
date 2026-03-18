# GitHub 仓库创建和推送指南

## 📋 第一步：在 GitHub 上创建仓库

### 方式 A：通过 GitHub 网页创建（推荐）

1. **登录 GitHub**
   - 访问 https://github.com
   - 登录你的账号（kingqiu）

2. **创建新仓库**
   - 点击右上角的 `+` 号
   - 选择 `New repository`

3. **填写仓库信息**
   ```
   Repository name: clawdbot-weather-notify
   Description: Clawdbot 天气推送脚本 - 自动推送每日天气预报和穿衣建议到 Discord
   Public/Private: 选择 Public（公开）或 Private（私有）
   ❌ 不要勾选 "Add a README file"
   ❌ 不要勾选 "Add .gitignore"
   ❌ 不要勾选 "Choose a license"
   ```

4. **点击 `Create repository`**

5. **记录仓库地址**
   ```
   HTTPS: https://github.com/kingqiu/clawdbot-weather-notify.git
   SSH:   git@github.com:kingqiu/clawdbot-weather-notify.git
   ```

### 方式 B：使用 GitHub CLI（如果安装了 gh）

```bash
# 安装 gh（如果还没安装）
# Ubuntu/Debian
sudo apt install gh

# 登录
gh auth login

# 创建仓库
gh repo create clawdbot-weather-notify \
  --public \
  --description "Clawdbot 天气推送脚本 - 自动推送每日天气预报和穿衣建议到 Discord"
```

---

## 📤 第二步：推送到 GitHub

### 在 VPS 上执行以下命令：

```bash
cd /tmp/clawdbot-weather-notify

# 添加远程仓库（使用你在第一步创建的仓库地址）
git remote add origin https://github.com/kingqiu/clawdbot-weather-notify.git

# 推送到 GitHub
git push -u origin master
```

### 如果需要认证：

**方式 A：使用 Personal Access Token（推荐）**

1. **生成 Token**
   - 访问 https://github.com/settings/tokens
   - 点击 `Generate new token` → `Generate new token (classic)`
   - 勾选权限：
     - ✅ `repo`（完整仓库访问权限）
   - 点击 `Generate token`
   - **复制 token**（只显示一次！）

2. **使用 Token 推送**
   ```bash
   git push -u origin master
   # 用户名：输入 kingqiu
   # 密码：粘贴刚才复制的 token（不是 GitHub 密码！）
   ```

**方式 B：使用 SSH 密钥（更安全）**

```bash
# 1. 生成 SSH 密钥（如果还没有）
ssh-keygen -t ed25519 -C "your_email@example.com"

# 2. 查看公钥
cat ~/.ssh/id_ed25519.pub

# 3. 添加到 GitHub
#    - 访问 https://github.com/settings/keys
#    - 点击 `New SSH key`
#    - 粘贴公钥内容
#    - 点击 `Add SSH key`

# 4. 改用 SSH 地址推送
git remote set-url origin git@github.com:kingqiu/clawdbot-weather-notify.git
git push -u origin master
```

---

## ✅ 第三步：验证推送成功

1. **访问仓库页面**
   ```
   https://github.com/kingqiu/clawdbot-weather-notify
   ```

2. **检查文件是否都在**
   - ✅ README.md
   - ✅ LICENSE
   - ✅ weather-notify-v3.sh
   - ✅ weather-query-city.sh
   - ✅ cron-manager.sh

3. **检查 README.md 显示是否正常**

---

## 📥 第四步：在另一台电脑上克隆和使用

### 克隆仓库

```bash
# 方式 A：HTTPS
git clone https://github.com/kingqiu/clawdbot-weather-notify.git ~/clawd/scripts/weather-notify

# 方式 B：SSH（如果配置了 SSH 密钥）
git clone git@github.com:kingqiu/clawdbot-weather-notify.git ~/clawd/scripts/weather-notify

# 进入目录
cd ~/clawd/scripts/weather-notify
```

### 后续步骤

参考 README.md 中的"快速开始"部分：

1. 修改配置（Discord 频道 ID、默认城市）
2. 设置执行权限
3. 手动测试
4. 添加定时任务

---

## 🔧 常见问题

### Q1：推送时提示 "Authentication failed"

**解决：**
- 使用 Personal Access Token（不是密码）
- 或者配置 SSH 密钥

### Q2：推送时提示 "Permission denied"

**解决：**
- 检查仓库地址是否正确
- 确认你有该仓库的推送权限

### Q3：看不到 README.md

**解决：**
- 等待几秒刷新页面
- 检查文件是否真的推送成功

### Q4：想要删除仓库重新创建

**解决：**
1. 访问仓库页面
2. Settings → Scroll to bottom → "Delete this repository"
3. 按提示操作

---

## 📝 快速命令参考

```bash
# ===== VPS 上 =====

# 1. 进入仓库目录
cd /tmp/clawdbot-weather-notify

# 2. 添加远程仓库
git remote add origin https://github.com/kingqiu/clawdbot-weather-notify.git

# 3. 推送（需要认证）
git push -u origin master

# ===== 目标电脑上 =====

# 4. 克隆仓库
git clone https://github.com/kingqiu/clawdbot-weather-notify.git ~/clawd/scripts/weather-notify

# 5. 进入目录
cd ~/clawd/scripts/weather-notify

# 6. 查看安装说明
cat README.md

# 7. 修改配置
vim weather-notify-v3.sh

# 8. 测试
./weather-notify-v3.sh
```

---

## 🎯 完成后你将拥有

- ✅ GitHub 仓库：https://github.com/kingqiu/clawdbot-weather-notify
- ✅ 完整的脚本和文档
- ✅ 可以在任何电脑上 `git clone` 使用
- ✅ 方便版本管理和更新

---

**准备好后，告诉我推送成功了！** 🚀
