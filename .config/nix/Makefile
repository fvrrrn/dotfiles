HOSTNAME = $(shell hostname)
GC_KEEP_DAYS ?= 14

ifndef HOSTNAME
 $(error Hostname unknown)
endif

switch:
	sudo nixos-rebuild switch --flake .#${HOSTNAME} -L
	sudo nix-collect-garbage --delete-older-than $(GC_KEEP_DAYS)d

boot:
	sudo nixos-rebuild boot --flake .#${HOSTNAME} -L

test:
	sudo nixos-rebuild test --flake .#${HOSTNAME} -L

update:
	nix flake update

upgrade:
	make update && make switch
