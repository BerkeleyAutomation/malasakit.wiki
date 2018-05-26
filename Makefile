BUILD_PATH=build
SOURCES=Home.md Setup.md Guidelines-for-Contributing.md Deploying-to-Production.md Models.md Local-Storage.md Service-Workers.md Translation.md Feature-Phone.md User-Interface.md Site-Administration.md
INTERMEDIARY_TARGETS=$(addprefix $(BUILD_PATH)/,$(SOURCES:.md=.pdf))
TARGET=$(BUILD_PATH)/malasakit-wiki.pdf
MARGIN=22

all: $(TARGET)

$(TARGET): $(BUILD_PATH) $(INTERMEDIARY_TARGETS)
	pdfunite $(INTERMEDIARY_TARGETS) $(TARGET)

.SECONDEXPANSION:
$(INTERMEDIARY_TARGETS): $$(patsubst $(BUILD_PATH)/%.pdf,%.md,$$@) $(BUILD_PATH)
	$(eval PAGE_NAME=$(patsubst $(BUILD_PATH)/%.pdf,%,$@))
	$(eval HTML=$(BUILD_PATH)/$(PAGE_NAME).html)
	$(eval HTML_HEADER=$(BUILD_PATH)/header-$(PAGE_NAME).html)
	echo '<h1>$(shell echo $(PAGE_NAME) | sed -e 's/-/ /g')</h1>' > $(HTML_HEADER)
	pandoc -s --from=markdown_github --to=html5 --css=$(shell git rev-parse --show-toplevel)/assets/css/github.css --include-before-body=$(HTML_HEADER) $< -o $(HTML)
	sed -i -e "s/img src=\"\(.*\)\"/img src=\"$(shell git rev-parse --show-toplevel | sed -e 's/\//\\\//g')\/\1\"/g" $(HTML)
	wkhtmltopdf -T $(MARGIN) -B $(MARGIN) -L $(MARGIN) -R $(MARGIN) $(HTML) $@
	rm $(HTML)
	rm $(HTML_HEADER)

$(BUILD_PATH):
	mkdir -p $(BUILD_PATH)

clean:
	rm -rf $(BUILD_PATH)
