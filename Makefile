SERVER_IP=154.12.226.221
SERVER_USER=root
SERVER_PATH=/root/ai-api
ARCHIVE_NAME=ai-api.tar.gz

.PHONY: deploy logs n8n-logs

deploy:
	@echo "📦 Compressing files..."
	@rm -f $(ARCHIVE_NAME)
	tar --exclude='__pycache__' --exclude='.DS_Store' --exclude='venv' -czf $(ARCHIVE_NAME) app Dockerfile docker-compose.yml requirements.txt
	@echo "🚀 Uploading to $(SERVER_IP)..."
	scp $(ARCHIVE_NAME) $(SERVER_USER)@$(SERVER_IP):/root/
	@echo "🛠️  Building and Starting Services on Server..."
	ssh $(SERVER_USER)@$(SERVER_IP) "mkdir -p $(SERVER_PATH) && tar -xzf /root/$(ARCHIVE_NAME) -C $(SERVER_PATH) && cd $(SERVER_PATH) && docker-compose down && docker-compose up --build -d"
	@echo "✅ Deployment initiated! Use 'make logs' to watch the progress."

logs:
	ssh $(SERVER_USER)@$(SERVER_IP) "docker logs -f ai_api_container"

n8n-logs:
	ssh $(SERVER_USER)@$(SERVER_IP) "docker logs -f n8n_container"
