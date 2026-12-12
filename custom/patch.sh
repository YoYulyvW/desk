#!/usr/bin/env bash
# 构建期注入：自建服务器地址 / 公钥 / 预设固定密码
# 用法: bash custom/patch.sh <HOST> <KEY> [PASSWORD]
set -euo pipefail

HOST="${1:?需要 HOST}"
KEY="${2:?需要 KEY}"
PASS="${3:-}"
CFG="libs/hbb_common/src/config.rs"
PRESET="src/custom_preset.rs"

[ -f "$CFG" ] || { echo "找不到 $CFG（子模块没拉？）" >&2; exit 1; }

sed -i -E "s#^pub const RENDEZVOUS_SERVERS:.*#pub const RENDEZVOUS_SERVERS: \&[\&str] = \&[\"$HOST\"];#" "$CFG"
sed -i -E "s#^pub const RS_PUB_KEY:.*#pub const RS_PUB_KEY: \&str = \"$KEY\";#" "$CFG"

grep -qF "\"$HOST\"" "$CFG" || { echo "HOST 未写入" >&2; exit 1; }
grep -qF "\"$KEY\"" "$CFG" || { echo "KEY 未写入" >&2; exit 1; }

echo "server patched:"
grep -nE '^pub const (RENDEZVOUS_SERVERS|RS_PUB_KEY)' "$CFG"

if [ -n "$PASS" ]; then
  [ -f "$PRESET" ] || { echo "找不到 $PRESET" >&2; exit 1; }
  sed -i -E "s#^const PRESET_PASSWORD: &str = \".*\";#const PRESET_PASSWORD: \&str = \"$PASS\";#" "$PRESET"
  grep -qF "\"$PASS\"" "$PRESET" || { echo "PASSWORD 未写入" >&2; exit 1; }
  echo "preset password injected (length ${#PASS})"
else
  echo "no preset password"
fi
