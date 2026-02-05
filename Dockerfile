# Start from the Golang Alpine image for the build stage
FROM --platform=${BUILDPLATFORM:-linux/amd64} golang:1.25.6-alpine

ARG TARGETPLATFORM
ARG BUILDPLATFORM
ARG TARGETOS
ARG TARGETARCH

LABEL maintainer="RAHMAT AL ZAMI <hi@imzami.com>"

# Install git for fetch dependencies and tzdata for timezone support
RUN apk add --no-cache git tzdata

# Set up the working directory and copy the source code
RUN mkdir /app
ADD . /app/
WORKDIR /app/cmd/h2go

# Build the application
# CGO_ENABLED=0 ensures a statically linked binary
ENV CGO_ENABLED=0
# Build with version information injected via ldflags
RUN GOOS=${TARGETOS} GOARCH=${TARGETARCH} GOFLAGS=-buildvcs=false go build -ldflags "-s -w -X main.version=$(git describe --tags) -X main.commit=$(git rev-parse HEAD)" -o h2go .
CMD ["/app/cmd/h2go/h2go"]

# Start a fresh image from scratch for the final artifact
FROM scratch

# Copy the binary from the build stage
COPY --from=0 /app/cmd/h2go/h2go /h2go

# Copy timezone data for proper time handling
COPY --from=0 /usr/share/zoneinfo /usr/share/zoneinfo
ENV TZ=Asia/Dhaka

# Set the entrypoint
ENTRYPOINT ["/h2go"]