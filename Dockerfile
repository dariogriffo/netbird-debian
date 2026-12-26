FROM debian:bookworm

ARG netbird_VERSION
ARG BUILD_VERSION
ARG FULL_VERSION
ARG ARCH
ARG NETBIRD_RELEASE

RUN mkdir -p /output/usr/bin \
    /output/usr/lib/systemd/system \
    /output/usr/share/doc/netbird \
    /output/usr/share/bash-completion/completions \
    /output/usr/share/fish/vendor_completions.d \
    /output/usr/share/zsh/vendor-completions \
    /output/DEBIAN

COPY ${NETBIRD_RELEASE}/netbird /output/usr/bin/
COPY ${NETBIRD_RELEASE}/completions/netbird /output/usr/share/bash-completion/completions/
COPY ${NETBIRD_RELEASE}/completions/netbird.fish /output/usr/share/fish/vendor_completions.d/
COPY ${NETBIRD_RELEASE}/completions/_netbird /output/usr/share/zsh/vendor-completions/
COPY output/netbird.service /output/usr/lib/systemd/system/
COPY output/DEBIAN/control /output/DEBIAN/
COPY output/DEBIAN/postinst output/DEBIAN/prerm output/DEBIAN/postrm /output/DEBIAN/
COPY output/copyright /output/usr/share/doc/netbird/
COPY output/changelog.Debian /output/usr/share/doc/netbird/
COPY output/README.md /output/usr/share/doc/netbird/

RUN sed -i "s/FULL_VERSION/${FULL_VERSION%_*}/" /output/usr/share/doc/netbird/changelog.Debian \
 && gzip -9n /output/usr/share/doc/netbird/changelog.Debian
RUN sed -i "s/netbird_VERSION/$netbird_VERSION/" /output/DEBIAN/control \
 && sed -i "s/BUILD_VERSION/$BUILD_VERSION/" /output/DEBIAN/control \
 && sed -i "s/SUPPORTED_ARCHITECTURES/$ARCH/" /output/DEBIAN/control

# Host umask leaks through COPY (trap 33): normalise the modes.
RUN chmod 755 /output/usr/bin/netbird /output/DEBIAN/postinst /output/DEBIAN/prerm /output/DEBIAN/postrm \
 && find /output/usr/share /output/usr/lib -type f -exec chmod 644 {} + \
 && find /output -type d -exec chmod 755 {} + \
 && chmod 644 /output/DEBIAN/control

RUN dpkg-deb --root-owner-group -Zxz --build /output /netbird_${FULL_VERSION}.deb
