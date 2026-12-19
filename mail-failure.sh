#!/usr/bin/env bash
# Failure mail of the KQXS workflow (Gmail SMTP + app password; secrets EmailFrom / EmailTo / EmailAppPassword).
# FAILED: "live", "nonlive" or "live,nonlive", written by scrape.mjs to its step output; empty when the run crashed,
# timed out or never started (install error) → DEFAULT_KIND of the job (watch: live, one-shot: nonlive).
set -euo pipefail

kinds="${FAILED:-$DEFAULT_KIND}"
body=""
for k in ${kinds//,/ }; do body+="có lỗi khi lấy kết quả ${k}"$'\r\n'; done
subject="=?UTF-8?B?$(printf '%s' 'Job hằng ngày trên github thất bại' | base64 -w0)?="

printf 'From: %s\r\nTo: %s\r\nSubject: %s\r\nMIME-Version: 1.0\r\nContent-Type: text/plain; charset=UTF-8\r\nContent-Transfer-Encoding: 8bit\r\n\r\n%s' \
  "$EMAIL_FROM" "$EMAIL_TO" "$subject" "$body" > mail.txt

curl -sS --fail --ssl-reqd --url 'smtps://smtp.gmail.com:465' \
  --user "${EMAIL_FROM}:${EMAIL_APP_PASSWORD// /}" \
  --mail-from "$EMAIL_FROM" --mail-rcpt "$EMAIL_TO" --upload-file mail.txt
echo "Đã gửi mail: ${kinds}"
