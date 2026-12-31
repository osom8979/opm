FROM jlesage/chromium:latest

ENV FFCAP_ENABLE=1
ENV FFCAP_DIR=/config/captures
ENV FFCAP_FULL_FETCH=1
ENV FFCAP_PORT=8080

COPY chromeweb.startapp.sh /startapp.sh
COPY chromeweb.policies.json /etc/chromium/policies/managed/chromeweb.json
COPY ffweb.capture.py /ffcap.py

# Alpine 3.25 의 mitmproxy 12 는 py3-mitmproxy-rs 와 버전이 맞지 않아 실행되지 않으므로 3.24 의 11 을 사용한다
RUN chmod +x /startapp.sh && \
    chmod 644 /etc/chromium/policies/managed/chromeweb.json /ffcap.py && \
    add-pkg font-wqy-zenhei --repository https://dl-cdn.alpinelinux.org/alpine/v3.19/community/ && \
    add-pkg 'mitmproxy<12' --repository https://dl-cdn.alpinelinux.org/alpine/v3.24/community/ && \
    add-pkg curl ca-certificates nss-tools && \
    mitmdump --version
