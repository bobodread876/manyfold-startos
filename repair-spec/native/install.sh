set -eu
cd /usr/lib
sha256sum -c /repair/nc/original.sha256
test "$(readlink libhdf5.so.311)" = libhdf5.so.311.3.0
test "$(readlink libhdf5_hl.so.310)" = libhdf5_hl.so.310.0.4
test "$(readlink libvtkIOHDF-9.5.so.1)" = libvtkIOHDF-9.5.so.9.5
test "$(readlink libAlembic.so.1.8)" = libAlembic.so.1.8.11
# Unused, optional VTK plug-ins and their private reverse dependencies link
# the retired HDF5 ABI. They must never appear in F3D's dependency list.
f3d --list-readers > /tmp/formats.before
ldd /usr/bin/f3d >/tmp/libs.before
for name in IOAMR IOCGNSReader IOCONVERGECFD IOERF IOFLUENTCFF IOIOSS IOVeraOut cgns ioss; do
    p="libvtk$name-9.5.so"
    if grep -qF "$p" /tmp/libs.before; then exit 27;fi
    test "$(readlink "$p.1")" = "$p.9.5"
    rm "$p.1" "$p.9.5"
done
rm libhdf5.so.311 libhdf5.so.311.3.0 libhdf5_hl.so.310 libhdf5_hl.so.310.0.4
for lib in libhdf5.so.320.3.1 libhdf5_hl.so.320.0.5 libvtkIOHDF-9.5.so.9.5 libAlembic.so.1.8.11 libnetcdf.so.22; do
    test ! -L "$lib"
    install -m 0755 "/repair/nc/$lib" "$lib"
done
ln -s libhdf5.so.320.3.1 libhdf5.so.320
ln -s libhdf5_hl.so.320.0.5 libhdf5_hl.so.320
install -m 0644 /repair/nc/libnetcdf.settings .
sha256sum -c /repair/nc/restored.sha256
install -d -m 0755 /usr/share/licenses/manyfold/netcdf
for f in COPYRIGHT native.json original.sha256 restored.sha256; do
    install -m 0644 /repair/nc/"$f" /usr/share/licenses/manyfold/netcdf/
done
if scanelf -qRF '%n' /usr/lib /usr/bin /usr/local /usr/src/app | grep -E 'libhdf5(_hl)?[.]so[.](311|310)';then exit 28;fi
f3d --list-readers >/tmp/formats.after
cmp /tmp/formats.before /tmp/formats.after
rm /tmp/formats.before /tmp/libs.before /tmp/formats.after
