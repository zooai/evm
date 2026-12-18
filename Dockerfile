FROM golang:1.26.5-bookworm AS builder
ENV GOTOOLCHAIN=auto
ARG GITHUB_TOKEN
ARG GITHUB_ACTOR
WORKDIR /build
ENV GOPRIVATE=lux.network/*,hanzo.ai/*,zap-proto.io/*,zoo.ngo/*
ENV GONOPROXY=lux.network/*,hanzo.ai/*,zap-proto.io/*,zoo.ngo/*
ENV GONOSUMDB=lux.network/*,hanzo.ai/*,zap-proto.io/*,zoo.ngo/*
RUN git config --global url."https://${GITHUB_ACTOR}:${GITHUB_TOKEN}@github.com/".insteadOf "https://github.com/"
COPY go.mod ./
RUN go mod download || true
COPY . .
ENV CGO_ENABLED=0
RUN rm -f go.sum && go mod tidy && go build -o zoo-evm .

FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y ca-certificates && rm -rf /var/lib/apt/lists/*
COPY --from=builder /build/zoo-evm /usr/local/bin/zoo-evm
ENTRYPOINT ["zoo-evm"]
