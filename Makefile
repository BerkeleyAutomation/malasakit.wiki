BUILD_PATH=build
SOURCES=Home.md Setup.md Translation.md
INTERMEDIARY_TARGETS=$(addprefix $(BUILD_PATH)/,$(SOURCES:.md=.pdf))
TARGET=$(BUILD_PATH)/malasakit-wiki.pdf

all: $(TARGET)

$(TARGET): $(BUILD_PATH) $(INTERMEDIARY_TARGETS)
	pdfunite $(INTERMEDIARY_TARGETS) $(TARGET)

.SECONDEXPANSION:
$(INTERMEDIARY_TARGETS): $$(patsubst $(BUILD_PATH)/%.pdf,%.md,$$@) $(BUILD_PATH)
	$(eval PAGE_NAME=$(patsubst $(BUILD_PATH)/%.pdf,%,$@))
	$(eval HTML=$(BUILD_PATH)/$(PAGE_NAME).html)
	$(eval HTML_HEADER=$(BUILD_PATH)/header-$(PAGE_NAME).html)
	echo '<h1>$(PAGE_NAME)</h1>' > $(HTML_HEADER)
	pandoc -s --from=markdown_github --to=html5 --css=$(shell git rev-parse --show-toplevel)/assets/css/github.css --include-before-body=$(HTML_HEADER) $< -o $(HTML)
	wkhtmltopdf -T 25 -B 25 -L 25 -R 25 $(HTML) $@
	rm $(HTML)
	rm $(HTML_HEADER)

$(BUILD_PATH):
	mkdir -p $(BUILD_PATH)

clean:
	rm -rf $(BUILD_PATH)
