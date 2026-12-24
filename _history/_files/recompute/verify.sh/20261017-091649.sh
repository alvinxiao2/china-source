#!/usr/bin/env bash
# verify.sh —— 中国信源公开面「第三者独立复算」脚本
#
# 用法：
#   bash verify.sh [BASE_URL | 本地目录]
#   默认 BASE_URL = https://qianyuan.ltd/china-source
#   本地目录示例：bash verify.sh ./china-source
#
# 复算 4 个公开数字（只读公开面，不读未上线的内部计数文件）：
#   1) cn/llms.txt   实体条目数 = 匹配 ^[[:space:]]*\|.*\.jsonld 的行数
#   2) en/llms.txt   实体条目数 = 同上
#   3) sitemap.xml   <loc> 出现次数
#   4) index.html    文本「共 N 条实体」里的 N
#   逐项与下方 EXPECT_* 期望值比对。
#
# 退出码：
#   0  全对（打印 DIFF=0）
#   1  有差异（打印逐项差异；DIFF≠0）
#   2  目标无法获取（网络失败 / 目标无法识别 / 缺 curl）
#   3  HTTP 非 200 或本地文件不存在（含 404）
#   4  内容解析不出条目（拿到错误页或格式变更）
#
# 本脚本只认公开 URL 与相对路径；不含任何内部路径、主机名、端口、凭据。

set -u

# —— 期望值（与 README / index.html 同源同值）——
EXPECT_CN_LLMS=461
EXPECT_EN_LLMS=461
EXPECT_SITEMAP_LOC=902
EXPECT_INDEX_ENTITIES=922

BASE="${1:-https://qianyuan.ltd/china-source}"
BASE="${BASE%/}"

die() { local c="$1"; shift; printf 'ERROR: %s\n' "$*" >&2; exit "$c"; }

errfile="$(mktemp 2>/dev/null || echo "/tmp/verify.$$.err")"
tmpfile="$(mktemp 2>/dev/null || echo "/tmp/verify.$$.tmp")"
cleanup() { rm -f "$errfile" "$tmpfile"; }
trap cleanup EXIT

fetch() { # $1 = 相对路径；成功时把正文打到 stdout
  local rel="$1" url="$BASE/$1" code
  if [ -d "$BASE" ]; then
    [ -f "$BASE/$rel" ] || die 3 "本地文件不存在: $BASE/$rel"
    cat "$BASE/$rel" 2>/dev/null || die 2 "本地文件不可读: $BASE/$rel"
    return 0
  fi
  case "$BASE" in
    http://*|https://*) ;;
    *) die 2 "无法识别的目标: $BASE（需以 http(s):// 开头，或为已存在目录）" ;;
  esac
  command -v curl >/dev/null 2>&1 || die 2 "缺少 curl，无法联网复算"
  code="$(curl -sS -L --max-time 30 -o "$tmpfile" -w '%{http_code}' "$url" 2>"$errfile")" \
    || die 2 "网络获取失败: $url —— $(tr '\n' ' ' <"$errfile" 2>/dev/null)"
  if [ "$code" != "200" ]; then
    die 3 "HTTP $code: $url（文件不存在或不可读）"
  fi
  cat "$tmpfile"
}

CN="$(fetch cn/llms.txt)";  rc=$?; [ "$rc" -eq 0 ] || exit "$rc"
EN="$(fetch en/llms.txt)";  rc=$?; [ "$rc" -eq 0 ] || exit "$rc"
SM="$(fetch sitemap.xml)";  rc=$?; [ "$rc" -eq 0 ] || exit "$rc"
IX="$(fetch index.html)";   rc=$?; [ "$rc" -eq 0 ] || exit "$rc"

CN_N="$(printf '%s\n' "$CN" | grep -cE '^[[:space:]]*\|.*\.jsonld' || true)"
EN_N="$(printf '%s\n' "$EN" | grep -cE '^[[:space:]]*\|.*\.jsonld' || true)"
SM_N="$(printf '%s\n' "$SM" | grep -c '<loc>' || true)"
IX_N="$(printf '%s\n' "$IX" | grep -oE '共[[:space:]]*[0-9]+[[:space:]]*条实体' | head -1 | grep -oE '[0-9]+' || true)"

[ "${CN_N:-0}" -gt 0 ] || die 4 "解析不出条目: cn/llms.txt 无匹配行（^[[:space:]]*\\|.*\\.jsonld）"
[ "${EN_N:-0}" -gt 0 ] || die 4 "解析不出条目: en/llms.txt 无匹配行（^[[:space:]]*\\|.*\\.jsonld）"
[ "${SM_N:-0}" -gt 0 ] || die 4 "解析不出条目: sitemap.xml 无 <loc>"
[ -n "${IX_N:-}" ]     || die 4 "解析不出条目: index.html 找不到「共 N 条实体」"

DIFF=0
check() { # $1 标签, $2 实测, $3 期望
  if [ "$2" = "$3" ]; then
    printf '%-24s got=%-6s expect=%-6s OK\n' "$1" "$2" "$3"
  else
    printf '%-24s got=%-6s expect=%-6s FAIL (差 %+d)\n' "$1" "$2" "$3" "$(( $2 - $3 ))"
    DIFF=$(( DIFF + 1 ))
  fi
}

case "$BASE" in
  http://*|https://*) MODE="远程 URL" ;;
  *) MODE="本地目录" ;;
esac
echo "target: $BASE  [$MODE]"
echo "--- 复算 ---"
check "cn/llms.txt 实体条目" "$CN_N" "$EXPECT_CN_LLMS"
check "en/llms.txt 实体条目" "$EN_N" "$EXPECT_EN_LLMS"
check "sitemap.xml <loc>"    "$SM_N" "$EXPECT_SITEMAP_LOC"
check "index.html 自称实体"  "$IX_N" "$EXPECT_INDEX_ENTITIES"

echo "--- 交叉核对（不影响退出码）---"
echo "llms cn+en = $(( CN_N + EN_N )) ; sitemap <loc> = $SM_N"
echo "注: sitemap 含非实体页；llms 与 sitemap 的差可能是版本滞后（见 README）"

echo "DIFF=$DIFF"
[ "$DIFF" -eq 0 ] && exit 0 || exit 1
