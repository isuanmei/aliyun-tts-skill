# 阿里云百炼 Qwen-TTS Skill 安装指南

## 安装方式

### 方式一：复制到 OpenClaw Skills 目录
```bash
# 解压到 OpenClaw skills 目录
unzip aliyun-tts-skill.zip -d ~/.openclaw/skills/

# 赋予执行权限
chmod +x ~/.openclaw/skills/aliyun-tts/scripts/*.sh
```

### 方式二：手动复制
```bash
mkdir -p ~/.openclaw/skills/aliyun-tts/scripts
cp aliyun_tts.sh ~/.openclaw/skills/aliyun-tts/scripts/
chmod +x ~/.openclaw/skills/aliyun-tts/scripts/aliyun_tts.sh
cp SKILL.md ~/.openclaw/skills/aliyun-tts/
```

## 依赖

```bash
# ffmpeg（macOS）
brew install ffmpeg

# Python3（默认已有）
```

## 配置 API Key

在 `~/.openclaw/agents/video/workspace/TOOLS.md` 中添加：
```bash
export DASHSCOPE_API_KEY="sk-你的百炼APIKey"
```

百炼 API Key 获取：https://bailian.console.aliyun.com/

## 使用方法

```bash
# 默认输出 Opus 格式
./aliyun_tts.sh "要念的文本" output.opus

# 指定音色（Cherry 女声）
./aliyun_tts.sh "你好" hello.opus Cherry Chinese

# 指定音色（Rocky 男声）
./aliyun_tts.sh "你好" hello.opus Rocky Chinese
```

## 参数说明

| 参数 | 默认值 | 说明 |
|------|--------|------|
| text | 必填 | 要合成的文本 |
| output.opus | /tmp/tts_TIMESTAMP.opus | 输出文件路径 |
| voice | Cherry | 音色 ID |
| language | Chinese | 语言类型 |
| model | qwen3-tts-flash | 模型名 |

## 输出格式

默认输出 **Opus** 格式（48kbps VBR），体积小、音质好，适合语音内容。
