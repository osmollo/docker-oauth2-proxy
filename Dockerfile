FROM alpine:3.24.1 AS builder

ARG OAUTH2_PROXY_VERSION=v7.15.3

RUN apk add --no-cache curl grep sed

WORKDIR /tmp

RUN curl -L "https://github.com/oauth2-proxy/oauth2-proxy/releases/download/${OAUTH2_PROXY_VERSION}/oauth2-proxy-${OAUTH2_PROXY_VERSION}.linux-amd64.tar.gz" -o oauth2-proxy.tar.gz \
    && tar -xzf oauth2-proxy.tar.gz --strip-components=1

FROM alpine:3.24.1

RUN apk add --no-cache ca-certificates

COPY --from=builder /tmp/oauth2-proxy /bin/oauth2-proxy

EXPOSE 4180

ENTRYPOINT ["/bin/oauth2-proxy"]
