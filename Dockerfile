FROM ghcr.io/manyfold3d/manyfold-solo:0.155.0@sha256:5632a72ba7a65f9fb4ea33f040a32fbaaccf8ccf5e294d9088f084afc8a84139

# Bind the reviewed files for this CPU. Verify their manifest before running the installer.
ARG TARGETARCH
# The Solo package uses only SQLite. The base image stores group selection locally.
RUN --network=none cd /usr/src/app && bundle config set --local without development:test:mysql:postgres && grep -q "development:test:mysql:postgres" /usr/local/bundle/config
RUN --network=none --mount=type=bind,source=repair,target=/verified,ro \
    set -eu; \
    case "$TARGETARCH" in \
      arm64) cpu=aarch64; digest=a180b687b6425176950e83e31ca8b10a2c1227268fafba4fbaa3a996d52da184 ;; \
      amd64) cpu=x86_64; digest=06a3d925bd1a5053548f5f73ff45d1145722a1d8df186f1f760dd01a8e6cb5b9 ;; \
      *) exit 2 ;; \
    esac; \
    test ! -e /repair; \
    cp -R "/verified/$cpu" /repair; \
    cd /repair; \
    echo "$digest  SHA256SUMS" | sha256sum -c -; \
    sha256sum -c SHA256SUMS >/dev/null; \
    exec /bin/sh /repair/run.sh

# Verified viewer assets include regenerated Vite manifests and compressed variants.
RUN --network=none --mount=type=bind,source=repair/browser,target=/browser,ro \
    set -eu; cd /browser; \
    echo "e557b58be78aa84b3c36dc3ae08bac8232688b458cb6788e12d9964df53a2e59  SHA256SUMS" | sha256sum -c -; \
    echo "153bf97030a5e88164440545196ef879679a29e5e9dfa4bc7478585c1ce7dc58  STARTOS-WRAPPER.txt" | sha256sum -c -; \
    cd /browser/vite; test -z "$(find . -type l)"; \
    test "$(find . -type f | wc -l)" -eq "$(wc -l </browser/SHA256SUMS)"; \
    sha256sum -c /browser/SHA256SUMS >/dev/null; \
    dest=/usr/src/app/public/vite; test -d "$dest/.vite"; test ! -L "$dest"; \
    rm -rf "$dest"; cp -R /browser/vite "$dest"; \
    chmod -R a+rX "$dest"; mkdir -p /usr/share/licenses/manyfold; \
    echo "5116a408b797ea2a376f04574f94198570dea8762665e5e9e52e04d3b9ae165b  /browser/native-notices.txt" | sha256sum -c -; \
    cp /browser/native-notices.txt /usr/share/licenses/manyfold/; \
    echo "09b17dfc5e990779963b195c46ba6a7c8c261ed11c4d3b4d6bb23b6ea14f355d  /browser/client-notices.txt" | sha256sum -c -; \
    cp /browser/client-notices.txt /usr/share/licenses/manyfold/; \
    cp /browser/STARTOS-WRAPPER.txt /usr/share/licenses/manyfold/; \
    chmod 0644 /usr/share/licenses/manyfold/*.txt

# Staged files inherit the private build directory's umask. Only make
# the dependency lock and immutable archive cache readable by the app.
RUN --network=none set -eu; cd /usr/src/app; \
    test -f Gemfile.lock; test ! -L Gemfile.lock; \
    chmod 0644 Gemfile.lock; \
    find vendor/bundle/ruby/3.4.0/cache -type f -name '*.gem' -exec chmod 0644 {} +

# Check both sides of the viewer replacement. The manifest covers webfonts too.
RUN --network=none --mount=type=bind,source=repair/browser,target=/browser,ro \
    set -eu; cd /browser/kiri; \
    echo '28842622efa4046b998cb767bdaa3ca0357bed6c9551710c3968ea0cef27af59  SHA256SUMS' | sha256sum -c -; \
    sha256sum -c SHA256SUMS; \
    cd /usr/src/app/vendor/kiri_moto; \
    echo 'ff37272be8d9218902ad8b91ff61a126f986c0864c4a1145b56951d731ad74de  kiri.js' | sha256sum -c -; \
    echo '6d194571fb4fdd827fd581652a9ce7b0eadd4f9dcf6510392e28ae8b41e83689  run/engine.js' | sha256sum -c -; \
    echo 'b18d7911232056c3a2dc59ee92f2dd34221eb19abdebdc0dad62fb489c6f4860  run/worker.js' | sha256sum -c -; \
    echo 'fa70c21c84497d531b45561b84d67414dda8d95febad120f1539d8c11893b6f0  run/minion.js' | sha256sum -c -; \
    test ! -e webfonts; mkdir -m 0755 webfonts; \
    for f in kiri.js run/engine.js run/worker.js run/minion.js; do \
        test ! -L "$f"; cp "/browser/kiri/$f" "$f"; chmod 0644 "$f"; \
    done; \
    cp /browser/kiri/webfonts/fa-* webfonts/; chmod 0644 webfonts/*; \
    sha256sum -c /browser/kiri/SHA256SUMS; \
    echo "c2f0e5c14cf82f1d0092e112c778fbfd3a0a4385a7f2dfe51b9c0bd8c20bd968  /browser/kiri-notices.txt" | sha256sum -c -; \
    cp /browser/kiri-notices.txt /usr/share/licenses/manyfold/; \
    chmod 0644 /usr/share/licenses/manyfold/kiri-notices.txt

RUN --network=none --mount=type=bind,source=runtime,target=/runtime,ro set -eu; cd /runtime; echo "6261ff7b9fccef5d78b7f6bedf3255986a3c7d1e7a7e0da953b778ce572ffce6  hashes" | sha256sum -c -; sha256sum -c hashes; /bin/sh /runtime/trim.sh

RUN --network=none set -eu; cd /usr/src/app/vendor/bundle/ruby/3.4.0/extensions; \
    cpu=$(apk --print-arch); \
    for ext in bootsnap-1.27.1 nokogiri-1.19.8 puma-8.1.3 sqlite3-2.10.2 websocket-driver-0.9.2; do \
        test -d "$cpu-linux-musl/3.4.0/$ext"; \
        rm -f "$cpu-linux-musl/3.4.0/$ext/gem_make.out" "$cpu-linux-musl/3.4.0/$ext/mkmf.log"; \
    done; \
    test ! -L /var/log/apk.log; rm -f /var/log/apk.log; \
    touch -t 202612230000.00 /tmp/epoch-bound; \
    find /bin /etc /lib /usr /var /root /sbin /opt -xdev -newer /tmp/epoch-bound \
        ! -path /etc/hosts ! -path /etc/resolv.conf ! -path /etc/hostname \
        -exec touch -h -r /tmp/epoch-bound {} +; \
    rm /tmp/epoch-bound; touch -t 202612230000.00 /tmp /
