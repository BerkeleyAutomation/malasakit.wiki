BUILD_PATH=build
SOURCES=Setup.md Translation.md
INTERMEDIARY_TARGETS=$(addprefix $(BUILD_PATH)/,$(SOURCES:.md=.pdf))
TARGET=$(BUILD_PATH)/malasakit-wiki.pdf

all: $(TARGET)

$(TARGET): $(BUILD_PATH) $(INTERMEDIARY_TARGETS)

.SECONDEXPANSION:
$(INTERMEDIARY_TARGETS): $$(patsubst $(BUILD_PATH)/%.pdf,%.md,$$@) $(BUILD_PATH)

$(BUILD_PATH):
	mkdir -p $(BUILD_PATH)

clean:
	rm -rf $(BUILD_PATH)
