# The host of one group. scripts/host-image.sh prepares the files and builds it.
FROM debian:bookworm-slim
COPY game.x86_64 game.pck start.sh /srv/
RUN chmod 755 /srv/game.x86_64 /srv/start.sh && install -d -o 1000 -g 1000 /data
USER 1000
# Progress goes in /data: without a volume there, it ends with the container.
ENV HOME=/data XDG_DATA_HOME=/data ECHOES_TLS=proxy ECHOES_BIND=0.0.0.0 ECHOES_ROSTER=/roster/roster
EXPOSE 19347
CMD ["/srv/start.sh"]
