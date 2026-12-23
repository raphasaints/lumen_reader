#!/usr/bin/env bash
set -euo pipefail

FLUTTER_DIR="${HOME}/flutter"
if [ ! -x "${FLUTTER_DIR}/bin/flutter" ]; then
  git clone --depth 1 --branch stable https://github.com/flutter/flutter.git "${FLUTTER_DIR}"
fi
export PATH="${FLUTTER_DIR}/bin:${PATH}"
flutter --version
flutter config --enable-web
flutter create --platforms=web .
flutter pub get
if [ -n "${GOOGLE_OAUTH_CLIENT_ID:-}" ]; then
  sed -i "s#</head>#<meta name=\"google-signin-client_id\" content=\"${GOOGLE_OAUTH_CLIENT_ID}\"></head>#" web/index.html
fi
flutter build web --release --base-href / --dart-define=GOOGLE_OAUTH_CLIENT_ID="${GOOGLE_OAUTH_CLIENT_ID:-}"
