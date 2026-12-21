RESET = \033[0m
WHITE = \033[1;37m
BOLD = \033[1m
GREEN = \033[0;92m
YELLOW = \033[0;93m
CYAN = \033[0;96m

CLUSTER_NAME ?= iot
ARGOCD_PORT ?= 8080
export CLUSTER_NAME ARGOCD_PORT

help: ## Outputs this help screen
	@grep -E '(^[a-zA-Z0-9_-]+:.*?##.*$$)|(^##)' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}{printf "\033[32m%-30s$(RESET) %s\n", $$1, $$2}' | sed -e 's/\[32m##/[33m/'

### —— Start the services ——————————————————————————————————————————————————————————————

install: ## Install all the dependencies
	sudo ./scripts/install.sh
	@if [ ! -f "$$HOME/.bashrc" ] || ! grep -Fqx 'export CLUSTER_NAME="$${CLUSTER_NAME:-$(CLUSTER_NAME)}"' "$$HOME/.bashrc"; then printf '%s\n' 'export CLUSTER_NAME="$${CLUSTER_NAME:-$(CLUSTER_NAME)}"' >> "$$HOME/.bashrc"; fi
	@if [ ! -f "$$HOME/.bashrc" ] || ! grep -Fqx 'export ARGOCD_PORT="$${ARGOCD_PORT:-$(ARGOCD_PORT)}"' "$$HOME/.bashrc"; then printf '%s\n' 'export ARGOCD_PORT="$${ARGOCD_PORT:-$(ARGOCD_PORT)}"' >> "$$HOME/.bashrc"; fi

up: ## Starts the setup
	@./scripts/setup.sh 

### —— Stop —————————————————————————————————————————————————————————————————————————————

down: ## Stops the setup
	@./scripts/clean.sh

re: ## Rebuilds the setup
	@$(MAKE) down && $(MAKE) up

### — Test ——————————————————————————————————————————————————————————————————————————————

test: ## Tests the setup
	@./scripts/test.sh
