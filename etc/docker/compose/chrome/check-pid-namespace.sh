#!/bin/sh
# 이미지의 /usr/bin/check_pid_namespace 를 대체한다.
# 원본은 SYS_ADMIN 없이는 항상 실패하여 --no-sandbox 를 붙이지만,
# chrome.seccomp.json 을 사용하면 user namespace 로 샌드박스를 켤 수 있다.
exit 0
