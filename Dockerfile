FROM registry.access.redhat.com/hi/go:1.25-builder@sha256:b4b6726cab030fe1091e075334e7f035c3f47dadacdaad63ffdd9ebb76fe0b39 AS build
WORKDIR /workspace
COPY --chown=65532:0 go.mod go.sum ./
RUN go mod download
COPY --chown=65532:0 main.go ./
COPY --chown=65532:0 apis/ apis/
COPY --chown=65532:0 controllers/ controllers/
COPY --chown=65532:0 config/ config/
RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -o manager main.go

FROM registry.access.redhat.com/hi/static@sha256:cac22d5a26d90c14801f8e48cc99dcb8a08f270cdc9ebaa205ac5b29f8a3d2fa
COPY --from=build --chown=65532:0 /workspace/manager /manager
USER 65532:65532
ENTRYPOINT ["/manager"]
