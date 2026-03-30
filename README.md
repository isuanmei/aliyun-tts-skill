# 阿里云百炼 Qwen-TTS Skill

基于阿里云百炼平台 Qwen3-TTS 的语音合成 Skill，支持中文/英文语音合成，输出 Opus 格式。

## 安装

```bash
# 克隆到 OpenClaw skills 目录
git clone https://github.com/isuanmei/aliyun-tts-skill.git ~/.openclaw/skills/aliyun-tts

# 赋予执行权限
chmod +x ~/.openclaw/skills/aliyun-tts/scripts/*.sh
```

## 配置

在 `~/.openclaw/agents/video/workspace/TOOLS.md` 中添加：

```bash
export DASHSCOPE_API_KEY="sk-你的百炼APIKey"
```

API Key 获取：https://bailian.console.aliyun.com/

## 使用

```bash
./aliyun_tts.sh "要念的文本" output.opus [voice] [language] [model]

# 示例
./aliyun_tts.sh "你好世界" hello.opus

# 指定音色（Rocky 男声）
./aliyun_tts.sh "Hello" hello.opus Rocky English
```

## 参数

| 参数 | 默认值 | 说明 |
|------|--------|------|
| text | 必填 | 要合成的文本 |
| output | `/tmp/tts_TIMESTAMP.opus` | 输出路径 |
| voice | `Cherry` | 音色 ID |
| language | `Chinese` | 语言 |
| model | `qwen3-tts-flash` | 模型名 |

## 音色

| voice | 风格 |
|-------|------|
| `Cherry` | 甜美女声（默认） |
| `Rocky` | 成熟男声 |

## 依赖

- `curl`
- `python3`
- `ffmpeg`（macOS: `brew install ffmpeg`）

## License

MIT
