# VM Operations Runbook

The application is deployed with Docker Compose. Ansible manages the VM's
administrator access, SSH daemon, and host firewall. The inventory uses the
existing `news` SSH alias; the host's address and credentials are not stored in
this repository.

## Requirements

- Ansible installed on the control machine.
- The existing `news` SSH alias can connect to the droplet as `root` for the
  one-time bootstrap.
- Root's authorized public keys are the keys intended for the `amake` account.

## Bootstrap and harden

1. Create the named administrator, reusing the root account's authorized
   public keys:

   ```sh
   ansible-playbook ansible/bootstrap.yml -e ansible_user=root
   ```

2. Verify a fresh SSH connection and passwordless sudo as `amake`:

   ```sh
   ssh -T -o User=amake news 'id && sudo -n id -u'
   ```

   The command should show user `amake` and then `0`. Do not continue if it
   fails.

3. Apply SSH and firewall hardening while connected as `amake`:

   ```sh
   ansible-playbook ansible/harden.yml
   ```

   The playbook disables root SSH and password authentication, keeps
   public-key authentication enabled, and configures UFW to allow SSH, HTTP,
   and HTTPS from any IP while denying other unsolicited inbound traffic.
   Outbound traffic remains allowed. It validates `sshd` configuration before
   reloading the service.

4. Verify the new connection still works:

   ```sh
   ssh -T -o User=amake news 'id && sudo -n id -u'
   ```

The `amake` account has passwordless sudo so Ansible and the backup command can
run unattended. Treat its SSH key as a root-equivalent credential. The
DigitalOcean account-level firewall is not managed by this playbook.

## Manual backup

Run this from the repository on your local machine:

```sh
make backup
```

The command runs the existing database and local-files backup in the `backups`
container, verifies the compressed archives on the server, packages them, and
downloads the result to `~/Downloads/tt-rss/`. Override `BACKUP_DIR` if you
prefer another local destination. The downloaded archive contains private
account and feed data; protect it accordingly. This is a manual local copy,
not an off-site or automatic backup.

## Recovery

Keep the downloaded archive separate from the droplet. Before relying on it,
test a restore into an isolated PostgreSQL instance and a separate tt-rss
volume; do not restore over production without a deliberate maintenance and
rollback plan.
