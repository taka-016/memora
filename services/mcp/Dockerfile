FROM dart:3.14.0 AS build
WORKDIR /workspace
COPY packages/memora_core/ packages/memora_core/
COPY services/mcp/pubspec.yaml services/mcp/pubspec.lock services/mcp/
WORKDIR /workspace/services/mcp
RUN dart pub get --enforce-lockfile
COPY services/mcp/bin/ bin/
COPY services/mcp/lib/ lib/
RUN dart compile exe bin/server.dart -o /server

FROM scratch
COPY --from=build /runtime/ /
COPY --from=build /usr/share/zoneinfo/ /usr/share/zoneinfo/
COPY --from=build /server /server
ENV MEMORA_MCP_BIND_ADDRESS=0.0.0.0
USER 65532:65532
ENTRYPOINT ["/server"]
