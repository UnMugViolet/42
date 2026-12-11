
RESET = \033[0m
WHITE = \033[1;37m
BOLD = \033[1m
GREEN = \033[0;92m
YELLOW = \033[0;93m
CYAN = \033[0;96m

LOGIN = csolari

VAGRANT = vagrant

help: ## Outputs this help screen
	@grep -E '(^[a-zA-Z0-9_-]+:.*?##.*$$)|(^##)' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}{printf "\033[32m%-30s$(RESET) %s\n", $$1, $$2}' | sed -e 's/\[32m##/[33m/'

## —— Vagrant Handling ——————————————————————————————————————————————————————————————

up: ## Starts the Vagrant VMs and provisions them
	@$(VAGRANT) up

down: ## Stops the Vagrant VMs
	@$(VAGRANT) halt

restart: ## Restarts the Vagrant VMs
	@$(VAGRANT) reload

suspend: ## Suspends the Vagrant VMs
	@$(VAGRANT) suspend

destroy: ## Destroys the Vagrant VMs
	@$(VAGRANT) destroy -f

validate: ## Validates the Vagrantfile
	@$(VAGRANT) validate

re: ## Rebuilds the Vagrant VMs
	@$(VAGRANT) destroy -f && $(MAKE) up

## —— Vagrant Dev Utilities —————————————————————————————————————————————————————————————

status-vm: ## Displays the status of the Vagrant VMs
	@$(VAGRANT) status

## —— K3s Cluster Handling ——————————————————————————————————————————————————————————————

server: ## Connects to the K3s server VM
	@$(VAGRANT) ssh $(LOGIN)S

status: ## Displays the status of the K3s cluster
	@$(VAGRANT) ssh $(LOGIN)S -c "sudo kubectl get nodes && sudo kubectl get pods --all-namespaces"

.PHONY: help up down restart re suspend destroy status-vm server status
