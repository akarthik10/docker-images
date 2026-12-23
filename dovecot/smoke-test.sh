#!/bin/sh
# Build-time check: the config parses, a passwd-file user can log in, and their maildir
# opens. Runs during the image build and leaves nothing behind.
set -eu
printf 'smoke@test.invalid:{plain}smoke-password\n' > /etc/imap.passwd
doveconf -n > /dev/null
dovecot
sleep 2
doveadm auth login smoke@test.invalid smoke-password
if doveadm auth login nobody@test.invalid pass; then
  echo "an unknown user logged in" >&2; exit 1
fi
doveadm mailbox list -u smoke@test.invalid
doveadm stop
sleep 2
rm -rf /etc/imap.passwd /srv/mail/smoke@test.invalid /run/dovecot /var/lib/dovecot/*
echo "dovecot smoke test passed"
