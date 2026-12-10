#!/bin/bash
srcdir=.
topdir=$srcdir
domain=scourge

echo 'Creating po/POTFILES.in ...'

 ( find src -name '*.cpp' -print && find src -name '*.h' -print && find data/config -name '*.cfg' -print && find data/maps -name '*.cfg' -print && find data/script -name '*.nut' -print ) > src/po/POTFILES.in

pushd src/po
make update-po
popd
for lang in `cat $srcdir/src/po/LINGUAS`
do
  mkdir -p $srcdir/data/translations/$lang/LC_MESSAGES
  cp -f $topdir/src/po/$lang.gmo $srcdir/data/translations/$lang/LC_MESSAGES/$domain.mo

done

