#!/bin/bash


LOCAL_VER=$(aws --version | awk '{print $1}' | cut -d/ -f2)
LATEST_VER=$(wget -qO- "https://raw.githubusercontent.com/aws/aws-cli/v2/CHANGELOG.rst" | grep -m 1 -E '^[0-9]+\.[0-9]+\.[0-9]+' | tr -d '[:space:]')


if [ "$LOCAL_VER" != "$LATEST_VER" ]; then

### local install
mkdir -p ~/.local/tmp
export TMPDIR="$HOME/.local/tmp"
cd $TMPDIR
if [ -f "awscliv2.zip" ]; then rm -f awscliv2.zip; fi
if [ -d "aws" ]; then rm -rf aws; fi
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
./aws/install -u -i ~/.local/aws -b ~/.local/bin


### version clean
mkdir -p ~/.local/tmp
export TMPDIR="$HOME/.local/tmp"
cd ~/.local/aws/v2
CURRENT_VER=$(basename $(readlink current))
find . -maxdepth 1 -mindepth 1 ! -name "current" ! -name "$CURRENT_VER" -exec rm -rf {} +

fi



