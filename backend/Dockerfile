FROM golang:1.26-bookworm

ARG PGPBASE_REF=main

RUN git clone --depth 1 --branch ${PGPBASE_REF} https://github.com/pgpbase/server /opt/pgpbase
WORKDIR /opt/pgpbase
RUN make build

RUN mkdir -p state tls logs
VOLUME ["/opt/pgpbase/state", "/opt/pgpbase/tls", "/opt/pgpbase/logs"]

EXPOSE 3000 7443 7444 9911 9913

COPY entrypoint.sh /entrypoint.sh
ENTRYPOINT ["/entrypoint.sh"]
