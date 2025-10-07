# ./Dockerfile
FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl git tini nodejs npm \
 && rm -rf /var/lib/apt/lists/*

# Install Claude Code CLI from npm
RUN npm i -g @anthropic-ai/claude-code

# Create non-root user
RUN useradd -m -u 10001 appuser
USER 10001
WORKDIR /workspace

ENTRYPOINT ["/usr/bin/tini","--"]
CMD ["bash", "-lc", "echo 'Container ready. Run: claude --help'; sleep infinity"]
