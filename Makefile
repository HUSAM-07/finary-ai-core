.PHONY: start setup ollama check-ollama

# Default target
start: check-ollama
	@echo "Starting Rails application..."
	@bin/dev

# Setup Ollama models
setup: check-ollama
	@echo "Pulling required Ollama models..."
	@ollama pull llama3.1
	@ollama pull sqlcoder:7b
	@echo "Models pulled successfully."

# Check if Ollama is running, start if not
check-ollama:
	@echo "Checking Ollama status..."
	@if ! pgrep -x "ollama" > /dev/null; then \
		echo "Ollama is not running. Starting Ollama server..."; \
		ollama serve > /dev/null 2>&1 & \
		sleep 5; \
	else \
		echo "Ollama is already running."; \
	fi

# Alias for setup
ollama: setup
