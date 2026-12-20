#!/usr/bin/env bash
set -euo pipefail

install_dir="$HOME/.local/aws"
bin_dir="$HOME/.local/bin"
tmp_dir=$(mktemp -d "${TMPDIR:-/tmp}/update-awscli2.XXXXXXXX")
trap 'rm -rf -- "$tmp_dir"' EXIT

curl -fsSL "https://raw.githubusercontent.com/aws/aws-cli/v2/CHANGELOG.rst" -o "$tmp_dir/CHANGELOG.rst"
latest_version=$(awk '/^[0-9]+\.[0-9]+\.[0-9]+$/ { print; exit }' "$tmp_dir/CHANGELOG.rst")
if [[ -z "$latest_version" ]]; then
    echo "Could not determine the latest AWS CLI version." >&2
    exit 1
fi

local_version=""
if [[ -x "$bin_dir/aws" ]]; then
    aws_version=$("$bin_dir/aws" --version)
    if [[ "$aws_version" =~ ^aws-cli/([0-9]+\.[0-9]+\.[0-9]+) ]]; then
        local_version=${BASH_REMATCH[1]}
    else
        echo "Could not determine the installed AWS CLI version." >&2
        exit 1
    fi
fi

if [[ "$local_version" != "$latest_version" ]]; then
    if [[ $(uname -s) != Linux || $(uname -m) != x86_64 ]]; then
        echo "The AWS CLI installer is only supported on Linux x86_64." >&2
        exit 1
    fi
    mkdir -p "$bin_dir"
    curl -fsSL "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "$tmp_dir/awscliv2.zip"
    unzip -q "$tmp_dir/awscliv2.zip" -d "$tmp_dir"
    install_args=(--install-dir "$install_dir" --bin-dir "$bin_dir")
    if [[ -d "$install_dir/v2" ]]; then
        install_args+=(--update)
    fi
    "$tmp_dir/aws/install" "${install_args[@]}"
fi

version_dir="$install_dir/v2"
if [[ ! -L "$version_dir/current" ]]; then
    echo "AWS CLI current version link is missing; no versions were removed." >&2
    exit 1
fi
version_dir=$(cd "$version_dir" && pwd -P)
current_dir=$(readlink -f "$version_dir/current")
current_version=${current_dir##*/}
if [[ "${current_dir%/*}" != "$version_dir" ||
      ! "$current_version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ||
      ! -d "$current_dir" ]]; then
    echo "Invalid AWS CLI current version link; no versions were removed." >&2
    exit 1
fi

for old_dir in "$version_dir"/*; do
    old_version=${old_dir##*/}
    if [[ "$old_version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ &&
          "$old_version" != "$current_version" && -d "$old_dir" && ! -L "$old_dir" ]]; then
        rm -rf -- "$old_dir"
    fi
done
