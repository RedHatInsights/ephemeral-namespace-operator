FROM registry.access.redhat.com/hi/go:1.27-builder@sha256:3c415ae3d7abfb97c38c218bfebdb4e2c3f9515440306aa7d13ccbe513294735 AS build
WORKDIR /workspace
COPY --chown=65532:0 go.mod go.sum ./
RUN go mod download
COPY --chown=65532:0 main.go ./
COPY --chown=65532:0 apis/ apis/
COPY --chown=65532:0 controllers/ controllers/
COPY --chown=65532:0 config/ config/
RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -o manager main.go

FROM registry.access.redhat.com/hi/static@sha256:a40de62106cb9a119a7877dd1ebfa91ba7a3e6f1b300ee6cb299eaa48e348d3d
COPY --from=build --chown=65532:0 /workspace/manager /manager
USER 65532:65532
ENTRYPOINT ["/manager"]
