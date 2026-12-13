# syntax=docker/dockerfile:1
#
ARG IMAGEBASE=frommakefile
#
FROM ${IMAGEBASE}
#
ARG TARGETPLATFORM
ARG VERSION
ARG VERSIOND
ARG NPROC=8
#
RUN set -xe \
    # && apk add --no-cache --purge -uU \
    #     --repository http://dl-cdn.alpinelinux.org/alpine/edge/testing \
    #     snapraid \
    #     snapraid-doc \
#
    && apk add --no-cache -uU \
        curl \
        smartmontools \
        tzdata \
        util-linux \
        zlib \
        zstd \
    && apk add --no-cache -uU --virtual .build-dependencies \
        build-base \
        linux-headers \
        musl-dev \
        zip \
        zlib-dev \
        zstd-dev \
#
    && mkdir -p /tmp/snapraid \
    && curl \
        -o /tmp/snapraid-${VERSION}.tar.gz \
        -jSLN https://github.com/amadvance/snapraid/releases/download/v${VERSION}/snapraid-${VERSION}.tar.gz \
    && tar -xzf /tmp/snapraid-${VERSION}.tar.gz -C /tmp/snapraid --strip 1 \
    && cd /tmp/snapraid \
    && ./configure \
        --enable-warning-as-error \
        --prefix=/usr \
        --sysconfdir=/etc \
        --mandir=/usr/share/man \
        --localstatedir=/var \
    && make -j${NPROC} \
    # && make check \
    && make install \
#
    && mkdir -p /tmp/snapraidd \
    && curl \
        -o /tmp/snapraid-daemon-${VERSION}.tar.gz \
        -jSLN https://github.com/amadvance/snapraid-daemon/releases/download/v${VERSIOND}/snapraid-daemon-${VERSIOND}.tar.gz \
    && tar -xzf /tmp/snapraid-daemon-${VERSION}.tar.gz -C /tmp/snapraidd --strip 1 \
    && cd /tmp/snapraidd \
    && ./configure \
        $(case ${TARGETPLATFORM} in \
            # don't fail armhf/armv7l/i386 build for compile time warning in function 'mg_write_gzip':
            # format '%x' expects argument of type 'unsigned int', but argument 4 has type 'long long unsigned int'
            "linux/amd64"  | \
            "linux/arm64"  | "linux/arm/v8" | \
            "linux/ppc64le"| \
            "linux/riscv64"| \
            "linux/s390x"  ) \
            echo "--enable-warning-as-error";; \
        esac) \
        --prefix=/usr \
        --sysconfdir=/etc \
        --mandir=/usr/share/man \
        --localstatedir=/var \
    && make -j${NPROC} \
    # && make check \
    && make install \
#
    && apk del --purge .build-dependencies \
    && rm -rf /var/cache/apk/* /tmp/*
#
COPY root/ /
#
VOLUME /data/ /etc/snapraid/ /var/snapraid/ /var/log/snapraid/
#
EXPOSE 7627
#
HEALTHCHECK \
    --interval=2m \
    --retries=5 \
    --start-period=5m \
    --timeout=10s \
    CMD \
    wget --quiet --tries=1 --no-check-certificate --spider \
        ${HEALTHCHECK_URL:-"http://localhost:7627/"} \
        || exit 1
#
# ENTRYPOINT ["/usershell"]
# CMD ["snapraid", "status", "-v"]
