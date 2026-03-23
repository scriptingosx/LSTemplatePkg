#!/bin/sh

# template script to build a signed distribution pkg

# Permission is granted to use this code in any way you want.
# Credit would be nice, but not obligatory.
# Provided "as is", without warranty of any kind, express or implied.

export PATH=/usr/bin:/bin:/usr/sbin:/sbin

# edit these variables for your org

pkgname="LSTemplate"
version="1"
identifier="com.scriptingosx.lstemplate"
install_location="/"
minOSVersion="11.0"

# some device management system require the pkg to be signed
# replace this with the name of your Developer ID _Installer_ certificate
# e.g. "Developer ID Installer: Armin Briegel (JME5BW3F3R)"
# use `security find-identity -p codesigning -v` to list available certs
# set to "" to not sign pkg
signature=""

# do not edit below here

projectfolder=$(dirname "$0")
buildfolder="${projectfolder}/build"
payloadfolder="${projectfolder}/payload"

if [ ! -d "${payloadfolder}" ]; then
    echo "no payload found at ${payloadfolder}!"
    exit 1
fi

if [ ! -e "${buildfolder}" ]; then
    mkdir "${buildfolder}"
fi

# clean xattrs from payload
xattr -c -r "${payloadfolder}"

# build the component package
if ! pkgbuild --root "${payloadfolder}" \
              --identifier "${identifier}" \
              --version "${version}" \
              --ownership recommended \
              --install-location "${install_location}" \
              --min-os-version "${minOSVersion}" \
              --compression latest \
              "${buildfolder}/${pkgname}.pkg"
then
    returncode=$?
    echo "pkgbuild failed with return code $returncode"
    exit $returncode
fi

# build the distribution package
if [ -n "$signature" ]; then
    productbuild --package "${buildfolder}/${pkgname}.pkg" \
                 --sign "${signature}" \
                 --identifier "${identifier}" \
                 --version "${version}" \
                 "${buildfolder}/${pkgname}-${version}.pkg"
else
    productbuild --package "${buildfolder}/${pkgname}.pkg" \
                 --identifier "${identifier}" \
                 --version "${version}" \
                 "${buildfolder}/${pkgname}-${version}.pkg"
fi 
returncode=$?
if [ $returncode -ne 0 ]; then
    echo "productbuild failed with return code $returncode"
    exit $returncode
fi
    
# remove interim component package file
rm "${buildfolder}/${pkgname}.pkg"

# reveal the result in Finder
open -R "${buildfolder}/${pkgname}-${version}.pkg"
