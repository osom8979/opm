#!/bin/sh

set -e # Exit immediately if a command exits with a non-zero status.
set -u # Treat unset variables as an error.

export HOME=/config

LOG_DIR=$HOME/log/chromium
OUTPUT_LOG=$LOG_DIR/output.log
ERROR_LOG=$LOG_DIR/error.log

rm -rf "$HOME"/chromium/Singleton*

# 동영상 캡처 프록시 (mitmproxy + /ffcap.py)
if [ "${FFCAP_ENABLE:-0}" = "1" ]; then
    MITM_CONF_DIR=$HOME/.mitmproxy
    MITM_CERT=$MITM_CONF_DIR/mitmproxy-ca-cert.pem
    MITM_LOG=$LOG_DIR/mitmproxy.log
    NSS_DB_DIR=$HOME/.pki/nssdb
    mkdir -p "$MITM_CONF_DIR" "$FFCAP_DIR" "$NSS_DB_DIR"

    mitmdump \
        --listen-host 127.0.0.1 \
        --listen-port "$FFCAP_PORT" \
        --set confdir="$MITM_CONF_DIR" \
        --set termlog_verbosity=warn \
        --set flow_detail=0 \
        -s /ffcap.py \
        >> "$MITM_LOG" 2>&1 &

    # 인증서가 생성될 때까지 대기
    for _ in $(seq 100); do
        [ -f "$MITM_CERT" ] && break
        sleep 0.1
    done
    if [ ! -f "$MITM_CERT" ]; then
        echo "mitmproxy failed to start:" >&2
        tail -n 5 "$MITM_LOG" >&2
        exit 1
    fi

    # Chromium 은 NSS DB(~/.pki/nssdb)에 등록된 CA 를 신뢰한다
    if [ ! -f "$NSS_DB_DIR/cert9.db" ]; then
        certutil -d "sql:$NSS_DB_DIR" -N --empty-password
    fi
    certutil -d "sql:$NSS_DB_DIR" -D -n ffcap 2> /dev/null || true
    certutil -d "sql:$NSS_DB_DIR" -A -t "C,," -n ffcap -i "$MITM_CERT"

    set -- "$@" "--proxy-server=http://127.0.0.1:$FFCAP_PORT"
fi

# 첫 실행 안내(chrome://intro)가 시작 페이지를 가리지 않게 한다
set -- "$@" --no-first-run

if [ -n "${CHROMEWEB_OPEN_URL:-}" ]; then
    set -- "$@" "$CHROMEWEB_OPEN_URL"
fi

/usr/bin/chromium-browser --version

# "$@": /etc/services.d/app/params (--user-data-dir, CHROMIUM_APP_URL, CHROMIUM_CUSTOM_ARGS)
exec /usr/bin/chromium-browser "$@" \
    >> "$OUTPUT_LOG" \
    2>> "$ERROR_LOG"
