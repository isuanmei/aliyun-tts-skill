# 阿里云百炼 Qwen-TTS Skill

语音合成（Text-to-Speech）Skill，基于阿里云百炼平台 Qwen-TTS API。

**触发场景：** 用户说"语音合成"、"TTS"、"文字转语音"、"念出来"、"读给我听"、"生成语音"、"配音"

---

## 配置

### API Key

百炼 API Key 获取地址：https://bailian.console.aliyun.com/

在 `~/.openclaw/agents/video/workspace/TOOLS.md` 中添加：

```bash
export DASHSCOPE_API_KEY="sk-你的百炼APIKey"
```

---

## 核心工具：aliyun_tts.sh

**位置：** `~/.openclaw/skills/aliyun-tts/scripts/aliyun_tts.sh`

```bash
./aliyun_tts.sh "要念的文本" [output.opus] [voice] [language] [model]
```

| 参数 | 默认值 | 说明 |
|------|--------|------|
| text | 必填 | 要合成的文本 |
| output.opus | `/tmp/tts_TIMESTAMP.opus` | 输出文件路径（默认 Opus 格式） |
| voice | `Cherry` | 音色 ID |
| language | `Chinese` | 语言类型 |
| model | `qwen3-tts-flash` | 模型名 |

---

## API 格式

```
POST https://dashscope.aliyuncs.com/api/v1/services/aigc/multimodal-generation/generation
Authorization: Bearer $DASHSCOPE_API_KEY
Content-Type: application/json

{
  "model": "qwen3-tts-flash",
  "input": {
    "text": "要合成的文本",
    "voice": "Cherry",
    "language_type": "Chinese"
  }
}
```

**响应：** JSON，含 `output.audio.url`（WAV 文件 URL，有效期 24 小时）。

**输出格式：** Opus（48kbps VBR，适合语音内容）。

---

## 推荐音色（已验证可用）

| voice | 风格 | 语言 |
|-------|------|------|
| `Cherry` | 甜美女声 | 中文/英文 |
| `Rocky` | 成熟男声 | 中文/英文 |

> 更多音色需在百炼平台「音色管理」开通。

---

## 模型推荐

| 模型 | 特点 | 场景 |
|------|------|------|
| `qwen3-tts-flash` | 快速、便宜 | 短视频、客服、旁白 |
| `qwen3-tts-instruct-flash` | 支持情感指令控制 | 有声书、角色配音 |
| `qwen3-tts-vd` | 声音设计（文本描述） | 品牌专属声音 |
| `qwen3-tts-vc` | 声音复刻（音频样本） | 克隆真实音色 |

---

## 相关文档

- 百炼平台：https://bailian.console.aliyun.com/
- Qwen-TTS 文档：https://help.aliyun.com/zh/model-studio/qwen-tts
