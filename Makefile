.PHONY: help build clean install test bootstrap

# Color output
BLUE := \033[0;34m
GREEN := \033[0;32m
YELLOW := \033[1;33m
NC := \033[0m # No Color

help: ## Show this help
	@echo "$(BLUE)SEAX Project - Available commands$(NC)"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  $(GREEN)%-20s$(NC) %s\n", $$1, $$2}'

build: ## Build the SEAX CLI binary
	@echo "$(BLUE)[Building SEAX CLI...]$(NC)"
	@mkdir -p bin
	@cd cmd/seax && go build -o ../../bin/seax .
	@echo "$(GREEN)[✓] Binary created: bin/seax$(NC)"

clean: ## Remove build artifacts
	@echo "$(BLUE)[Cleaning build artifacts...]$(NC)"
	@rm -rf bin/ dist/
	@go clean -cache
	@echo "$(GREEN)[✓] Cleaned$(NC)"

install: build ## Install SEAX CLI locally
	@echo "$(BLUE)[Installing SEAX...]$(NC)"
	@cp bin/seax /usr/local/bin/seax
	@chmod +x /usr/local/bin/seax
	@echo "$(GREEN)[✓] Installed to /usr/local/bin/seax$(NC)"

test: ## Run tests
	@echo "$(BLUE)[Running tests...]$(NC)"
	@go test -v -cover ./...

bootstrap: ## Run the bootstrap installer
	@echo "$(YELLOW)[Running SEAX bootstrap script...]$(NC)"
	@chmod +x scripts/install.sh
	@./scripts/install.sh

bootstrap-dry: ## Show what bootstrap would do (dry run)
	@echo "$(YELLOW)[Bootstrap dry run - review script]$(NC)"
	@cat scripts/install.sh | head -50

check-deps: ## Check Go dependencies
	@echo "$(BLUE)[Checking dependencies...]$(NC)"
	@go mod tidy
	@go mod verify

fmt: ## Format code
	@echo "$(BLUE)[Formatting code...]$(NC)"
	@go fmt ./...

lint: ## Run linter
	@echo "$(BLUE)[Linting code...]$(NC)"
	@golangci-lint run ./...

dev: ## Run in development mode
	@go run ./cmd/seax/main.go

info: ## Show SEAX environment info
	@go run ./cmd/seax/main.go info
