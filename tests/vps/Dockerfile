# A Debian 13 that starts with systemd, for tests/vps.sh. What the installer takes
# from the network is already here, and apt-get, ufw, sshd and rclone are pretended:
# the real ones are tried only on the machine itself.
FROM caddy:2 AS caddy
FROM buildpack-deps:trixie-curl AS tools
FROM geerlingguy/docker-debian13-ansible
COPY --from=tools /usr/lib/x86_64-linux-gnu/ /usr/lib/x86_64-linux-gnu/
COPY --from=tools /usr/bin/curl /usr/bin/gpg /usr/bin/
COPY --from=caddy /usr/bin/caddy /usr/bin/caddy
COPY age age-keygen /usr/bin/
COPY caddy.service /etc/systemd/system/
COPY pretend /usr/sbin/
RUN chmod 755 /usr/sbin/ufw /usr/sbin/sshd /usr/sbin/apt-get /usr/sbin/rclone \
 && useradd --system --user-group --create-home --home-dir /var/lib/caddy --shell /usr/sbin/nologin caddy \
 && install -d /etc/caddy /etc/ssh/sshd_config.d /etc/apt/keyrings && install -d -o caddy /var/log/caddy \
 && echo x > /etc/apt/keyrings/caddy.gpg \
 && printf '{\n\tlocal_certs\n\tskip_install_trust\n}\n' > /etc/caddy/Caddyfile
