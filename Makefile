define log
	printf "\n\e[1;34m====> %s <====\e[0m\n\n" $(1);
endef

UNAME_S := $(shell uname -s)
EXCLUDED_PACKAGES := launchagents/

ifeq ($(UNAME_S),Darwin)
EXCLUDED_PACKAGES += linux/
else ifeq ($(UNAME_S),Linux)
EXCLUDED_PACKAGES += mac/
endif

STOW_PACKAGES := $(filter-out $(EXCLUDED_PACKAGES),$(wildcard */))

.PHONY: all
all: setup-homebrew install-packages link setup-launchagents setup-tmux setup-yazi install-node install-global-npm setup-env-vars setup-zsh

.PHONY: link
link:
	@$(call log,"Setting up dotfiles")
	@stow $(STOW_PACKAGES)
ifeq ($(UNAME_S),Darwin)
	@stow --no-folding launchagents
endif

.PHONY: setup-launchagents
setup-launchagents: link
ifeq ($(UNAME_S),Darwin)
	@$(call log,"Setting up launch agents")
	@launchctl bootout gui/$$(id -u)/com.snikoletopoulos.aerospace-league-focus-toggle 2>/dev/null || true
	@launchctl bootstrap gui/$$(id -u) "$${HOME}/Library/LaunchAgents/com.snikoletopoulos.aerospace-league-focus-toggle.plist"
endif

.PHONY: setup-homebrew
setup-homebrew:
ifeq ($(UNAME_S),Linux)
	@$(call log,"Skipping Homebrew setup on Linux")
else
	@if ! [ -x "$$(command -v brew)" ]; then \
		$(call log,"Installing Homebrew") \
		bash -c "$$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"; \
	fi
	@$(call log,"Updating Homebrew")
	@brew update
endif

.PHONY: install-packages
install-packages:
ifeq ($(UNAME_S),Linux)
	@$(call log,"Skipping Homebrew packages on Linux")
else
	@$(call log,"Installing Homebrew packages")
	@brew bundle
endif

.PHONY: update
update:
	@topgrade

.PHONY: setup-tmux
setup-tmux:
	@$(call log,"Install tmux plugins")
	@if [ ! -d "$(HOME)/.config/tmux/plugins/tpm" ]; then \
		mkdir -p "$(HOME)/.config/tmux/plugins"; \
		git clone https://github.com/tmux-plugins/tpm "$(HOME)/.config/tmux/plugins/tpm"; \
	fi
	@~/.config/tmux/plugins/tpm/bin/install_plugins

.PHONY: setup-yazi
setup-yazi:
	@$(call log,"Setting up yazi")
	@ya pkg install
	@if [ ! -d "${HOME}/.config/yazi/plugins/yatline-catppuccin.yazi" ]; then \
		$(call log,"Install yatline-catppuccin.yazi") \
		git clone https://github.com/imsi32/yatline-catppuccin.yazi.git "${HOME}/.config/yazi/plugins/yatline-catppuccin.yazi"; \
	fi

.PHONY: install-node
install-node:
	@$(call log,"Install latest LTS Node.js")
	@fnm install --lts
	@fnm alias lts-latest default
	@fnm use lts-latest

.PHONY: install-global-npm
install-global-npm:
	@$(call log,"Install global npm packages")
	@npm install -g \
		@fsouza/prettierd \
		@typescript/native-preview \
		cspell \
		eas-cli \
		eslint \
		eslint_d \
		prettier \
		oxlint \
		oxlint-tsgolint \
		oxfmt \
		serve \
		neovim \
		port-whisperer \
		prisma \
		pretty-ts-errors-markdown \
		turbo \
		tree-sitter-cli \
		typescript

.PHONY: setup-zsh
setup-zsh:
	@$(call log,"Generate zsh completions")
	@zsh -ic generate_zsh_completions
	@$(call log,"Setting up zsh configuration")
	@zsh -ic compile_zsh_configs

.PHONY: setup-env-vars
setup-env-vars:
	@$(call log,"Setting up environment variables")
	@op inject -i ./terminal/dot-config/zsh/env.template -o ./terminal/dot-config/zsh/env.zsh
	@$(MAKE) setup-zsh
