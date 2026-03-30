#!/usr/bin/env bash
# 阿里云百炼 Qwen-TTS — 语音合成脚本
# 用法: ./aliyun_tts.sh "要念的文本" [output.opus] [voice] [language] [model]
#
# 环境变量:
#   DASHSCOPE_API_KEY  — 百炼 API Key（必填）
#   BASE_URL           — API 地址，默认 https://dashscope.aliyuncs.com/api/v1
#
# 依赖: curl, python3, ffmpeg (用于转 opus)

set -euo pipefail

TEXT="${1:-}"
OUTPUT="${2:-}"
VOICE="${3:-Cherry}"
LANGUAGE="${4:-Chinese}"
MODEL="${5:-qwen3-tts-flash}"
API_KEY="${DASHSCOPE_API_KEY:-}"
BASE_URL="${BASE_URL:-https://dashscope.aliyuncs.com/api/v1}"

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; NC='\033[0m'
error()   { echo -e "${RED}[ERROR]${NC} $1" >&2; }
info()    { echo -e "${GREEN}[INFO]${NC} $1"; }
warn()    { echo -e "${YELLOW}[WARN]${NC} $1"; }

check_deps() {
  for cmd in python3 ffmpeg; do
    command -v "$cmd" &>/dev/null || { error "缺少: $cmd"; exit 1; }
  done
}

check_key() {
  [[ -n "$API_KEY" ]] && return 0
  error "DASHSCOPE_API_KEY 未设置"
  error "请在 TOOLS.md 添加: export DASHSCOPE_API_KEY=你的APIKey"
  exit 1
}

check_text() {
  [[ -n "$TEXT" ]] && return 0
  error "用法: $0 <text> [output.opus] [voice] [language] [model]"
  error "示例: $0 \"你好世界\" /tmp/hello.opus"
  exit 1
}

# 转换 WAV 到 Opus
convert_to_opus() {
  local wav_file="$1"
  local opus_file="$2"
  # ffmpeg 转 opus（48kbps，适合语音）
  ffmpeg -y -i "$wav_file" \
    -acodec libopus \
    -b:a 48k \
    -vbr on \
    -compression_level 10 \
    "$opus_file" 2>/dev/null
}

main() {
  check_deps
  check_key
  check_text

  # 自动生成输出路径，默认 .opus
  if [[ -z "$OUTPUT" ]]; then
    OUTPUT="/tmp/tts_$(date +%s).opus"
  fi

  # 确保扩展名正确
  if [[ ! "$OUTPUT" =~ \.opus$ ]]; then
    # 如果手动指定了其他扩展名，保持原样；否则强制 .opus
    :
  fi

  info "📝 文本: ${TEXT:0:60}..."
  [[ ${#TEXT} -gt 60 ]] && info "  (全文 ${#TEXT} 字)"
  info "🎙️ 音色: $VOICE | 🌐 语言: $LANGUAGE | 🤖 模型: $MODEL"
  info "📁 输出: $OUTPUT"

  warn "正在合成..."

  # 创建临时 WAV 文件
  TEMP_WAV=$(mktemp /tmp/tts_wav_XXXXXX.wav)
  trap "rm -f '$TEMP_WAV'" EXIT

  # 调用百炼 TTS API
  AUDIO_URL=$(python3 -c "
import json, urllib.request, urllib.error, sys

key = '$API_KEY'
url = '$BASE_URL/services/aigc/multimodal-generation/generation'
text = '''$TEXT'''.replace('\"', '\\\"')

payload = json.dumps({
    'model': '$MODEL',
    'input': {
        'text': text,
        'voice': '$VOICE',
        'language_type': '$LANGUAGE'
    }
})

req = urllib.request.Request(
    url,
    data=payload.encode(),
    headers={
        'Authorization': f'Bearer {key}',
        'Content-Type': 'application/json'
    },
    method='POST'
)

try:
    with urllib.request.urlopen(req, timeout=60) as resp:
        d = json.loads(resp.read())
        audio_url = d.get('output', {}).get('audio', {}).get('url', '')
        if not audio_url:
            print('ERROR: No audio URL', file=sys.stderr)
            sys.exit(1)
        print(audio_url)
except urllib.error.HTTPError as e:
    print(f'HTTP Error {e.code}: {e.read().decode()[:300]}', file=sys.stderr)
    sys.exit(1)
except Exception as ex:
    print(f'Error: {ex}', file=sys.stderr)
    sys.exit(1)
" 2>&1) || { error "$AUDIO_URL"; exit 1; }

  info "获取到音频，正在下载..."

  # 下载 WAV 文件
  python3 -c "
import urllib.request, urllib.error
url = '$AUDIO_URL'
output = '$TEMP_WAV'
try:
    req = urllib.request.Request(url)
    with urllib.request.urlopen(req, timeout=60) as resp:
        data = resp.read()
        with open(output, 'wb') as f:
            f.write(data)
        print(f'Downloaded {len(data)} bytes')
except Exception as ex:
    print(f'Error: {ex}')
    exit(1)
" || exit 1

  # 转换到 Opus
  info "转换为 Opus 格式..."
  convert_to_opus "$TEMP_WAV" "$OUTPUT" || {
    error "Opus 转换失败"
    exit 1
  }

  if [[ -f "$OUTPUT" ]] && [[ -s "$OUTPUT" ]]; then
    SIZE=$(du -h "$OUTPUT" | cut -f1)
    info "✅ 完成: $OUTPUT (${SIZE})"
  else
    error "文件生成失败"
    exit 1
  fi
}

main
