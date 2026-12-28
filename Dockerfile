# Weblate on Railway.
#
# Upstream's published image is used as-is; the only change is a launcher shim that
# makes the Railway volume writable by the image's own unprivileged user.  Nothing is
# rebuilt, so `latest` keeps floating and every Weblate release reaches deployers.
FROM weblate/weblate:latest

# RUN and COPY inherit the base image's USER (1000), which cannot write to /app/bin.
USER root

COPY --chmod=0755 start-railway /app/bin/start-railway
COPY --chmod=0755 custom.css /app/theme/custom.css

RUN set -eux; \
    bash -n /app/bin/start-railway; \
    command -v setpriv; \
    mv /app/bin/start /app/bin/start.real; \
    mv /app/bin/start-railway /app/bin/start

# ENTRYPOINT ["/app/bin/start"] and CMD ["runserver"] are inherited from the base
# image and deliberately not restated: declaring an ENTRYPOINT here would empty CMD.
