#!/bin/sh
set -eu

project_root="$PWD"
flutter_sdk="$project_root/.flutter-sdk"

cd "$project_root/apps/app"
"$flutter_sdk/bin/flutter" build web --release

mkdir -p "$project_root/build/web"
cp -R "$project_root/apps/app/build/web/." "$project_root/build/web/"
