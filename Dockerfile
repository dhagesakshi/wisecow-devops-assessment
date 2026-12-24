
FROM debian:bookworm-slim

# Install application dependencies
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
       bash \
       fortune-mod \
       fortunes-min \
       cowsay \
       netcat-openbsd \
       ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Configure executable paths
ENV PATH="/usr/games:/usr/bin:/bin"

# Create application directory and assign non-root ownership
RUN mkdir -p /app \
    && chown 10001:10001 /app

WORKDIR /app

# Copy application source
COPY wisecow.sh /app/wisecow.sh

# Set permissions and ownership
RUN chown 10001:10001 /app/wisecow.sh \
    && chmod 755 /app/wisecow.sh

# Run as non-root user
USER 10001:10001

EXPOSE 4499

# Container health check
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD bash -c 'echo > /dev/tcp/127.0.0.1/4499' || exit 1

CMD ["bash", "/app/wisecow.sh"]
