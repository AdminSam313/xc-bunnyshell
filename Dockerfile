FROM golang:1.22-alpine AS builder

RUN apk add --no-cache git

WORKDIR /build
RUN git clone https://github.com/xct/xc.git .

# Build the binary; name it with embedded IP:port so xc auto-detects on client side
RUN go build -ldflags="-s -w" -o xc_86.107.168.186_10443 .

FROM alpine:3.19
RUN apk add --no-cache openssh-client bash sshpass

COPY --from=builder /build/xc_86.107.168.186_10443 /xc_86.107.168.186_10443
COPY deploy.sh /deploy.sh
RUN chmod +x /deploy.sh /xc_86.107.168.186_10443

CMD ["/deploy.sh"]
