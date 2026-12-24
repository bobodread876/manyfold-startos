ARG UP
FROM ${UP} AS ready
ARG TARGETARCH
ENV LD_LIBRARY_PATH=/opt/next/lib HDF5_ROOT=/opt/next
RUN --network=none --mount=type=bind,source=.,target=/ctx,ro set -eu; case "$TARGETARCH" in arm64) a=aarch64;;amd64) a=x86_64;;*)exit 1;;esac; cd /ctx/$a;for f in *.apk;do apk verify --no-network "./$f";tar -xzf "$f" -C / usr/include;done; tar -xzf imath-dev*.apk -C / usr/lib/cmake;cd /usr/lib;test ! -e libImath-3_2.so;ln -s libImath-3_2.so.30 libImath-3_2.so; ln -s libImath-3_2.so.30 libImath.so; mkdir /al /vt /nc;tar xzf /ctx/alembic.tgz -C /al --strip-components=1;tar xzf /ctx/vtk.tgz -C /vt --strip-components=1 VTK-9.5.2/IO/HDF;tar xzf /ctx/netcdf.tgz -C /nc --strip-components=1; ls /usr/lib/cmake/Imath; grep 'FILTER_SZIP 1' /opt/next/include/H5pubconf.h
FROM ready AS nc
WORKDIR /nc
RUN --network=none set -eu; CPPFLAGS="-I/opt/next/include -I/usr/include/libxml2" CFLAGS="-O2 -fstack-protector-strong -fPIC -D_FORTIFY_SOURCE=2" LDFLAGS="-L/opt/next/lib -Wl,-z,relro,-z,now" ./configure --prefix=/usr --enable-shared --disable-static --enable-mmap --enable-erange-fill --enable-cdf5 --enable-hdf5 --disable-dap-remote-tests > /nc/configure.out 2>&1 || { tail -22 configure.out; exit 9; }; tail -36 configure.out; make -j5 V=0 > /nc/build.out 2>&1 || { tail -32 build.out;exit 2; }; make DESTDIR=/ncstage2 install >/dev/null; readelf -d /ncstage2/usr/lib/libnetcdf.so.22 | grep libhdf5.so.320
FROM ready AS alembic
WORKDIR /al
RUN --network=none set -eu; cmake -B /al-build -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_CXX_FLAGS_RELEASE='-O2 -fstack-protector-strong -D_FORTIFY_SOURCE=2 -DNDEBUG' -DCMAKE_SHARED_LINKER_FLAGS='-Wl,-z,now,-z,relro' -DCMAKE_INSTALL_PREFIX=/usr -DCMAKE_PREFIX_PATH=/opt/next -DUSE_TESTS=OFF -DUSE_BINARIES=OFF -DUSE_HDF5=ON -DUSE_PYALEMBIC=OFF >/al-cfg 2>&1 || { tail -33 /al-cfg;exit 1; }; grep -i hdf /al-cfg|tail -5; cmake --build /al-build --parallel 4 >/al-bld 2>&1 || { tail -26 /al-bld;exit 1; }; DESTDIR=/al-out cmake --install /al-build >/dev/null;readelf -d /al-out/usr/lib/libAlembic.so.1.8|grep libhdf5.so.320
FROM ready AS vtk
WORKDIR /vt/IO/HDF
RUN --network=none --mount=type=bind,source=build-vtk,target=/tmp/build-vtk,ro sh /tmp/build-vtk
