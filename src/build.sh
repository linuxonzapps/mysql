#!/bin/bash
set -e -o pipefail
read -ra arr <<< "$@"
version=${arr[1]}
trap 0 1 2 ERR
# Extract DISTRO details for tagging
if [ -f /etc/os-release ]; then
    . /etc/os-release
    DISTRO="$ID-$VERSION_ID"
    if [ "$VERSION_CODENAME" != "" ]; then
        DISTRO="$ID-$VERSION_CODENAME"
    fi
fi
current_dir="$PWD"
echo $DISTRO > .distro_zab.txt
apt-get update && apt-get install sudo -y
# Clone linux-on-ibm-z to keep it current
bash /tmp/linux-on-ibm-z-scripts/MySQL/${version}/build_mysql.sh -y
# Create distribution package
cd $PWD/mysql-server/build && make package
mv mysql-${version}-linux-s390x.tar.gz $current_dir/
exit 0
