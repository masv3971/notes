# ==============================================================================
# Configuration Variables
# ==============================================================================

NAME                    := notes


# ==============================================================================
# Phony Targets Declaration
# ==============================================================================

.PHONY: vscode gh-install gh-auth site clean

SITE_DIR                := _site

site: ## Build slides and Markdown pages with a menu into _site/ (requires pandoc)
	$(info Building site in $(SITE_DIR))
	bash site/build.sh

clean: ## Remove build output
	rm -rf $(SITE_DIR)

vscode: gh-install ## Set up VS Code development environment
	$(info Installing sync-skills)
	sudo curl -fsSL -o /usr/local/bin/sync-skills.sh https://github.com/masv3971/coding-skills/releases/latest/download/sync-skills.sh &&\
	sudo chmod +x /usr/local/bin/sync-skills.sh


gh-install: ## Install GitHub CLI (gh)
	$(info Install GitHub CLI)
	@if ! command -v gh >/dev/null 2>&1; then \
		sudo mkdir -p -m 755 /etc/apt/keyrings && \
		curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo tee /etc/apt/keyrings/githubcli-archive-keyring.gpg > /dev/null && \
		sudo chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg && \
		echo "deb [arch=$$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null && \
		sudo apt-get update && \
		sudo apt-get install -y gh; \
	else \
		echo "gh already installed: $$(gh --version | head -1)"; \
	fi

gh-auth: gh-install ## Authenticate GitHub CLI
	$(info Authenticate GitHub CLI)
	@if gh auth status >/dev/null 2>&1; then \
		gh auth status; \
	else \
		gh auth login; \
	fi