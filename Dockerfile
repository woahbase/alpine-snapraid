# syntax=docker/dockerfile:1
#
ARG IMAGEBASE=frommakefile
#
FROM ${IMAGEBASE}
#
ARG VERSION
ARG NPROC=8
#
RUN set -xe \
    # && apk add --no-cache --purge -uU \
    #     --repository http://dl-cdn.alpinelinux.org/alpine/edge/testing \
    #     snapraid \
    #     snapraid-doc \
#
    && apk add --no-cache -uU \
        smartmontools \
        tzdata \
        util-linux \
    && apk add --no-cache -uU --virtual .build-dependencies \
        build-base \
        curl \
        linux-headers \
        musl-dev \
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
    && apk del --purge .build-dependencies \
    && rm -rf /var/cache/apk/* /tmp/*
#
# COPY root/ /
#
VOLUME /data/ /etc/snapraid/ /var/snapraid/
#
# HEALTHCHECK \
#     --interval=30m \
#     --retries=5 \
#     --start-period=5m \
#     --timeout=10s \
#     CMD \
#     snapraid ${HEALTHCHECK_ARGS:- status -v} || exit 1
#
ENTRYPOINT ["/usershell"]
CMD ["snapraid", "status", "-v"]
