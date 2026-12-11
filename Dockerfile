FROM registry.access.redhat.com/hi/go:1.27-builder@sha256:06cf886e77035ea9cb0e0a917f1d38d1028e56fa692a6e896563aa16e805a388 AS build
WORKDIR /workspace
COPY --chown=65532:0 go.mod go.sum ./
RUN go mod download
COPY --chown=65532:0 main.go ./
COPY --chown=65532:0 apis/ apis/
COPY --chown=65532:0 controllers/ controllers/
COPY --chown=65532:0 config/ config/
RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -o manager main.go

FROM registry.access.redhat.com/hi/static@sha256:695d6cfa709e0ffd52d0917a984f5196bef0c08014b514b564b5620174668194
COPY --from=build --chown=65532:0 /workspace/manager /manager
USER 65532:65532
ENTRYPOINT ["/manager"]
