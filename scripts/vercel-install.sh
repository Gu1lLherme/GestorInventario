#!/bin/sh
set -eu

project_root="$PWD"
flutter_sdk="$project_root/.flutter-sdk"

if [ ! -x "$flutter_sdk/bin/flutter" ]; then
  git clone --depth 1 --branch 3.47.4 \
    https://github.com/flutter/flutter.git "$flutter_sdk"
fi

"$flutter_sdk/bin/flutter" config --no-analytics
cd "$project_root/frontend"
"$flutter_sdk/bin/flutter" pub get
