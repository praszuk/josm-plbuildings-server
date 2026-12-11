.PHONY: install format format-check lint lint-check dprod-run drun clean dclean compile-deps upgrade-deps

SHELL := /bin/bash
VENV=josm-plbuildings-server-venv
APP_DIR=backend
PYTHON=python


install:
	pyenv virtualenv -f 3.11 $(VENV)
	pyenv local $(VENV)
	$(PYTHON) -m pip install -r $(APP_DIR)/requirements/requirements.txt -r $(APP_DIR)/requirements/requirements-dev.txt
	if [ -d ".git" ]; then $(PYTHON) -m pre_commit install; fi

format:
	$(PYTHON) -m ruff format $(APP_DIR)

format-check:
	$(PYTHON) -m ruff format --diff $(APP_DIR)

lint:
	$(PYTHON) -m ruff check --fix $(APP_DIR)

lint-check:
	$(PYTHON) -m ruff check --diff $(APP_DIR)

drun:
	docker compose -f docker-compose-dev.yml up

dprod-run:
	docker compose -f docker-compose-prod.yml up

dclean:
	docker compose -f docker-compose-dev.yml down
	docker compose -f docker-compose-prod.yml down

clean: dclean
	if [ -d ".git" ]; then $(PYTHON) -m pre_commit uninstall; fi
	rm -rf  __pycache__
	pyenv virtualenv-delete $(VENV)


compile-deps:
	pyenv exec pip-compile-multi --no-upgrade -d $(APP_DIR)/requirements/

upgrade-deps:
	for filename in $(APP_DIR)/requirements/*.in; do pur -r $$filename; done
	pyenv exec pip-compile-multi -d $(APP_DIR)/requirements/