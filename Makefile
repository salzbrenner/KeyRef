.PHONY: build run bundle clean install

PRODUCT = KeyRef
BUILD_DIR = .build/release
APP_DIR = $(PRODUCT).app
BUNDLE_DIR = $(APP_DIR)/Contents

build:
	swift build -c release

run:
	swift run

bundle: build
	mkdir -p $(BUNDLE_DIR)/MacOS
	mkdir -p $(BUNDLE_DIR)/Resources
	cp $(BUILD_DIR)/$(PRODUCT) $(BUNDLE_DIR)/MacOS/
	cp Resources/Info.plist $(BUNDLE_DIR)/
	-cp -R $(BUILD_DIR)/$(PRODUCT)_$(PRODUCT).bundle $(BUNDLE_DIR)/Resources/ 2>/dev/null
	@echo "Built $(APP_DIR)"

install: bundle
	mkdir -p ~/Applications
	cp -R $(APP_DIR) ~/Applications/
	@echo "Installed to ~/Applications/$(APP_DIR)"

clean:
	swift package clean
	rm -rf $(APP_DIR)
