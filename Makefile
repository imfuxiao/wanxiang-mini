PACKAGE_NAME ?= wanxiang-mini
ZIP_LEVEL ?= 9
OPENCC_DICT ?= opencc_dict

.PHONY: build clean

build:
	PACKAGE_NAME="$(PACKAGE_NAME)" \
	ZIP_LEVEL="$(ZIP_LEVEL)" \
	OPENCC_DICT="$(OPENCC_DICT)" \
	bash scripts/build.sh

clean:
	rm -rf dist
