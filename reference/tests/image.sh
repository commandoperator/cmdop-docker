#!/bin/sh
# The image of the CMDOP client, before it is published: image.sh <image> <version> <amd64|arm64>
set -eu
image=$1 version=$2 arch=$3
offline() { docker run --rm --network none --cap-drop ALL --security-opt no-new-privileges "$@"; }

test "$(docker image inspect --format '{{.Architecture}}' "$image")" = "$arch"
offline "$image" --version | grep -F "cmdop $version "
offline "$image" licenses | grep -ci license

case $arch in amd64) id=machine-linux-x86_64 ;; arm64) id=machine-linux-aarch64 ;; esac
expected=$(curl -fsSL https://install.cmdop.ai/releases/stable.json | jq -er --arg id "$id" '.signed.artifacts[] | select(.id == $id) | .sha256')
actual=$(offline --entrypoint sha256sum "$image" /opt/cmdop/bin/cmdop)
test "${actual%% *}" = "$expected"

# Nobody's identity is in the image, and nothing of the build.
offline --entrypoint sh "$image" -ec '
  test "$(id -u)" = 10001
  test ! -e "$HOME/.config" && test ! -e "$HOME/.local"
  test ! -e /tmp/install-cmdop.sh
  ! command -v curl
  # An update replaces the program in its own folder.
  cp /opt/cmdop/bin/cmdop /opt/cmdop/bin/cmdop.new && mv /opt/cmdop/bin/cmdop.new /opt/cmdop/bin/cmdop && cmdop --version > /dev/null'

# The identity is made on first use, differs between two volumes and stays with its volume.
a=cmdop-image-test-a-$$ b=cmdop-image-test-b-$$
trap 'docker volume rm -f "$a" "$b" > /dev/null' EXIT
key() { offline -v "$1:/home/cmdop" "$image" key; }
first=$(key "$a") again=$(key "$a") other=$(key "$b")
test -n "$first" && test "$first" = "$again" && test "$first" != "$other"

# Not signed in: it says what to run, and ends.
offline "$image" 2>&1 | grep -F 'cmdop setup'
# The certificates work: the client asks our server for the newest version.
docker run --rm "$image" update --check
echo "image $version $arch: ok"
