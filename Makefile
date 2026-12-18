IMAGE := dotfiles-test
UBUNTU_VERSION ?= 26.04

.PHONY: build run

build:
	@docker build -q -t $(IMAGE):$(UBUNTU_VERSION) --build-arg UBUNTU_VERSION=$(UBUNTU_VERSION) --build-arg USER=$(USER) .

run:
	@docker run --rm -it $(IMAGE):$(UBUNTU_VERSION)
