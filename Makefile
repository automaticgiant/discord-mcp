IMAGE ?= ghcr.io/automaticgiant/discord-mcp
TAG ?= latest
PLATFORM ?= linux/amd64

.PHONY: docker-build docker-push

docker-build:
	docker build --platform $(PLATFORM) -t $(IMAGE):$(TAG) .

docker-push: docker-build
	docker push $(IMAGE):$(TAG)
