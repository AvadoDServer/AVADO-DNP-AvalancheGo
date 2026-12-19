FROM --platform=linux/amd64 golang:1.22.2-bookworm as builder

ARG VERSION
WORKDIR /
RUN wget https://github.com/ava-labs/avalanchego/releases/download/$VERSION/avalanchego-linux-amd64-$VERSION.tar.gz
RUN tar zxvf avalanchego-linux-amd64-$VERSION.tar.gz
RUN mkdir -p /app
RUN mv avalanchego-$VERSION/* /app
FROM --platform=linux/amd64 node:18 as build-deps

# build wizard
WORKDIR /usr/src/app/wizard
COPY wizard .
RUN npm i
RUN npm run build

# Build final image
FROM --platform=linux/amd64 golang:1.22.2-bookworm

USER root

# copy avalanche executable
COPY --from=builder /app /usr/local/app
RUN chmod +x /usr/local/app/avalanchego

COPY --from=build-deps /usr/src/app/wizard/build /usr/local/wizard

RUN apt-get update
RUN apt-get install -y supervisor nginx curl openssl
RUN apt-get clean

COPY files/supervisord.conf /etc/supervisord/
COPY files/nginx.conf files/page-locations.conf https/https.conf.template /etc/nginx/
COPY https/https-cert.sh /opt/

# copy config files
COPY files/config /config 

RUN useradd nginx

# The page's own name is the only one its https server answers to
RUN sed -i "s/@HOST@/avalanchego.my.ava.do/g" /etc/nginx/https.conf.template \
    && chmod a+x /opt/https-cert.sh && nginx -t -q

# A list, not a line: with a line a shell is in front, and it does not pass on
# the stop signal. Every update then waited for minutes and killed the node.
ENTRYPOINT ["supervisord", "-n", "-c", "/etc/supervisord/supervisord.conf"]
