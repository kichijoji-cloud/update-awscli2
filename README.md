# update-awscli2

Update the local-user AWS CLI v2 installation and remove older installed versions,
keeping the version referenced by the installer's `current` link.

## Usage

On Linux x86_64, install or update AWS CLI v2 with:

```bash
bash install-awscli2.sh
```

The script requires Bash, curl, unzip, and internet access. It installs to
`~/.local/aws` and places the `aws` command in `~/.local/bin`. Ensure that
`~/.local/bin` is on your `PATH`. Running the script as root operates on root's
home directory; it does not clean other users' installations.

The script checks the AWS CLI changelog for the latest version and downloads the
AWS installer when the local version differs or is absent. It also removes old
version-numbered directories when the local installation is already up to date.
Other files are left untouched. If the update fails or the `current` link is
missing or invalid, no versions are removed.

See the [AWS installation instructions](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html)
for details on AWS CLI v2.
