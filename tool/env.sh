# Source from the project root in zsh or bash.
export PUB_HOSTED_URL="${PUB_HOSTED_URL:-https://pub.flutter-io.cn}"
export FLUTTER_STORAGE_BASE_URL="${FLUTTER_STORAGE_BASE_URL:-https://mirrors.sjtug.sjtu.edu.cn}"
export ANDROID_HOME="${ANDROID_HOME:-$HOME/Library/Android/sdk}"
export GRADLE_USER_HOME="$PWD/.gradle-rush"
export PATH="$ANDROID_HOME/platform-tools:$HOME/development/flutter/bin:$HOME/flutter/bin:$PATH"
jbr="/Applications/Android Studio.app/Contents/jbr/Contents/Home"
if [ -z "${JAVA_HOME:-}" ] && [ -x "$jbr/bin/java" ]; then
  export JAVA_HOME="$jbr"
fi
mkdir -p "$GRADLE_USER_HOME/init.d"
cp tool/mirrors.gradle "$GRADLE_USER_HOME/init.d/rush.gradle"
unset jbr
