set -eu
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends openssh-server ca-certificates
rm -rf /var/lib/apt/lists/* /etc/ssh/ssh_host_*
mkdir -p /run/sshd /root/.ssh /srv/www
chmod 700 /root/.ssh
