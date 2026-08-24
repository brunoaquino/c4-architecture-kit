.PHONY: validate render check

validate:
	bash scripts/validate.sh

render:
	bash scripts/render.sh

check: validate render
