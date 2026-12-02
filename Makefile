# ==============================================================================
# Configuration Variables
# ==============================================================================

NAME                    := notes


# ==============================================================================
# Phony Targets Declaration
# ==============================================================================

.PHONY: vscode gh-install gh-auth site clean

SITE_DIR                := _site
COURSES                 := $(patsubst %/,%,$(dir $(wildcard */handout.md)))

site: ## Build slides and handouts into _site/ (requires pandoc)
	$(info Building site in $(SITE_DIR))
	rm -rf $(SITE_DIR)
	mkdir -p $(SITE_DIR)
	touch $(SITE_DIR)/.nojekyll
	@set -e; for course in $(COURSES); do \
		mkdir -p $(SITE_DIR)/$$course; \
		cp $$course/slides.html $(SITE_DIR)/$$course/; \
		cp $$course/*.svg $$course/*.png $$course/*.jpg $(SITE_DIR)/$$course/ 2>/dev/null || true; \
		pandoc $$course/handout.md --standalone --toc --embed-resources \
			--lua-filter=site/links.lua --include-after-body=site/mermaid.html \
			--metadata title="$$course handout" -o $(SITE_DIR)/$$course/handout.html; \
	done
	@{ \
		echo '<!doctype html><meta charset="utf-8"><title>Notes</title><h1>Notes</h1><ul>'; \
		for course in $(COURSES); do \
			echo "<li>$$course: <a href=\"$$course/slides.html\">slides</a> | <a href=\"$$course/handout.html\">handout</a></li>"; \
		done; \
		echo '</ul>'; \
	} > $(SITE_DIR)/index.html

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