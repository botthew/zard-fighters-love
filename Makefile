.PHONY: help doctor run viewer export validate manifest concept watch pack sprites

help:
	@./tools/zf help

doctor:
	@./tools/zf doctor

run:
	@./tools/zf run

viewer:
	@./tools/zf viewer

export:
	@./tools/zf export

validate:
	@./tools/zf validate

manifest:
	@./tools/zf manifest

watch:
	@./tools/zf watch

pack:
	@./tools/zf pack

sprites:
	@./tools/zf sprites

concept:
	@./tools/zf concept $(ENTITY) $(POSE)
