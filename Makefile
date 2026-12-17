BACKUP_DIR ?= $(HOME)/Downloads/tt-rss
BACKUP_NAME ?= ttrss-$(shell date -u +%Y%m%dT%H%M%SZ).tar.gz
REMOTE_HOST ?= news
REMOTE_USER ?= amake

.PHONY: help backup

help:
	@printf '%s\n' 'make backup  Create and download a verified tt-rss backup'

backup:
	mkdir -p "$(BACKUP_DIR)"
	ssh -T -o User="$(REMOTE_USER)" "$(REMOTE_HOST)" 'sudo -n /usr/local/sbin/tt-rss-backup-export' > "$(BACKUP_DIR)/$(BACKUP_NAME)"
	tar -tzf "$(BACKUP_DIR)/$(BACKUP_NAME)" >/dev/null
	@printf 'Backup saved to %s/%s\n' "$(BACKUP_DIR)" "$(BACKUP_NAME)"
