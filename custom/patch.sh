#!/usr/bin/env bash
# 把自建服务器地址和公钥写进 hbb_common 的编译期常量
# 用法: bash custom/patch.sh <HOST> <KEY>
set -euo pipefail

HOST="${1:?需要 HOST}"
KEY="${2:?需要 KEY}"
CFG="libs/hbb_common/src/config.rs"

[ -f "$CFG" ] || { echo "找不到 $CFG（子模块没拉？）" >&2; exit 1; }

sed -i -E "s#^pub const RENDEZVOUS_SERVERS:.*#pub const RENDEZVOUS_SERVERS: \&[\&str] = \&[\"$HOST\"];#" "$CFG"
sed -i -E "s#^pub const RS_PUB_KEY:.*#pub const RS_PUB_KEY: \&str = \"$KEY\";#" "$CFG"

grep -qF "\"$HOST\"" "$CFG" || { echo "HOST 未写入" >&2; exit 1; }
grep -qF "\"$KEY\"" "$CFG" || { echo "KEY 未写入" >&2; exit 1; }

echo "patched:"
grep -nE '^pub const (RENDEZVOUS_SERVERS|RS_PUB_KEY)' "$CFG"
