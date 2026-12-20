# Shell-Script for removing old version of AWS-CLI2


## Summary

Shell-Script for bash removed past versions remaining after AWS-CLI2 update, leaving the latest version.


----

### Objective

#### Solution


AWS-CLI2 is not provided in a package installer such as pip, so updating with the AWS-distributed installer consumes approximately 210 MB of storage for each version update.
This script keeps only the latest version of the AWS-CLI2 installation file and deletes the older version.

- As an example of the problems caused by AWSCLI2, 20 updates occurred over a two-month period from February 2023 to the end of March 2023, squeezing 8 GB of storage.
- If you have separate installations for the root user and for user privileges, storage is squeezed for the directory where the installation is made (20 updates over 2 months in the aforementioned example would consume 16GB for the two installations)
- If you have only 10GB to 20GB of storage in VPS, cloud instances, containers, etc., the system may become dysfunctional.


----

### Detail

| Software | Version | note |
| :----------- | :--------- | :--- |
| bash| 5.0.17|The environment I built is bash 5.0.17. I guess it will work with bash and zsh under version 5.0, but it is not guaranteed.|


#### Install or update the AWS CLI

Please see there.
https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html


## install AWSCLIv2 for local user

~~~~
mkdir -p ~/.local/bin
touch ~/.local/bin/install-awscli2.sh
chmod +x ~/.local/bin/install-awscli2.sh
vim ~/.local/bin/install-awscli2.sh
~~~~

~~~~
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
~~~~


## PATH

~~~~
echo 'PATH=~/.local/bin:$PATH'>> ~/.bash_profile
source ~/.bash_profile
~~~~


## Usage


~~~~
~/.local/bin/install-awscli2.sh
~~~~

----

## Disclaimer

Please understand that we are not responsible for any damage caused by the use of this program.

----

## License

"autoremove-oldawscli2" is under [MIT license](https://en.wikipedia.org/wiki/MIT_License)


