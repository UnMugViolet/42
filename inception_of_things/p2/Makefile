
RESET = \033[0m
WHITE = \033[1;37m
BOLD = \033[1m
GREEN = \033[0;92m
YELLOW = \033[0;93m
CYAN = \033[0;96m

LOGIN = pjaguin


help: ## Outputs this help screen
	@grep -E '(^[a-zA-Z0-9_-]+:.*?##.*$$)|(^##)' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}{printf "\033[32m%-30s$(CLR_RESET) %s\n", $$1, $$2}' | sed -e 's/\[32m##/[33m/'

## —— Vagrant Handling ——————————————————————————————————————————————————————————————

up: ## Starts the Vagrant VMs and provisions them
	@vagrant up

down: ## Stops the Vagrant VMs
	@vagrant halt

restart: ## Restarts the Vagrant VMs
	@vagrant reload

suspend: ## Suspends the Vagrant VMs
	@vagrant suspend

destroy: ## Destroys the Vagrant VMs
	@vagrant destroy -f

## —— Vagrant Dev Utilities —————————————————————————————————————————————————————————————

status-vm: ## Displays the status of the Vagrant VMs
	@vagrant status

## —— K3s Cluster Handling ——————————————————————————————————————————————————————————————

server: ## Connects to the K3s server VM
	@vagrant ssh $(LOGIN)S

status: ## Displays the status of the K3s cluster
	@vagrant ssh $(LOGIN)S -c "sudo kubectl get nodes && sudo kubectl get pods --all-namespaces"

.PHONY: help up down restart suspend destroy status-vm server status
