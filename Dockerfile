# syntax=docker/dockerfile:1

# Standalone image build from source, used by .github/workflows/docker.yml.
# The release workflow builds binaries with GoReleaser and packages them
# with Dockerfile.goreleaser instead; this Dockerfile exists so a fork can
# build and publish an image without cutting a release.
#
# The build stage runs on the native build platform and cross-compiles the
# static binary, so multi-arch builds don't need QEMU for the Go toolchain.
FROM --platform=$BUILDPLATFORM golang:1.27-alpine AS build

ARG TARGETOS
ARG TARGETARCH
ARG VERSION=dev

WORKDIR /src

# Cache module downloads independently of the source tree.
COPY go.mod go.sum ./
RUN go mod download

COPY . .

# Match the release builds: a static binary built with the tags in
# build-tags.txt and the version embedded the same way GoReleaser does.
RUN CGO_ENABLED=0 \
    GOOS=${TARGETOS:-$(go env GOOS)} \
    GOARCH=${TARGETARCH:-$(go env GOARCH)} \
    go build -trimpath \
    -tags "$(cat build-tags.txt)" \
    -ldflags "-s -w -X main.version=$VERSION" \
    -o /out/tailcat ./cmd/tailcat

# Same base image as Dockerfile.goreleaser: CA certificates for DERP over
# TLS and a writable home for cached DERP maps and generated keys.
FROM gcr.io/distroless/static-debian12:nonroot

COPY --from=build /out/tailcat /usr/local/bin/tailcat

ENTRYPOINT ["/usr/local/bin/tailcat"]
