FTLC ?= ftlc
FTLC_CACHE ?= 1
FTLCFLAGS ?= -Os -Iinclude -Wall
BUILD ?= build

.PHONY: all clean test

all: $(BUILD)/ftlc-bind $(BUILD)/objc2ftlc $(BUILD)/hello_objc $(BUILD)/hello_m $(BUILD)/mkfont

# Single-step compile: ftlc -c emits FTLCUNIT text IR and re-runs all phases at link.
$(BUILD)/ftlc-bind: src/ftlc_bind.cpp include/ftlc_bind.hpp | $(BUILD)
	FTLC_CACHE=$(FTLC_CACHE) $(FTLC) $(FTLCFLAGS) $< -o $@

$(BUILD)/objc2ftlc: src/objc2ftlc.cpp | $(BUILD)
	FTLC_CACHE=$(FTLC_CACHE) $(FTLC) $(FTLCFLAGS) $< -o $@

$(BUILD)/hello_objc: examples/hello_objc.cpp include/ftlc_objc.hpp include/ftlc_bind.hpp $(BUILD)/ftlc-bind | $(BUILD)
	FTLC_CACHE=$(FTLC_CACHE) $(FTLC) $(FTLCFLAGS) $< -o $@
	$(BUILD)/ftlc-bind $@

$(BUILD)/hello_m: examples/hello.m $(BUILD)/objc2ftlc $(BUILD)/ftlc-bind include/ftlc_objc.hpp include/ftlc_bind.hpp | $(BUILD)
	$(BUILD)/objc2ftlc -o $(BUILD)/hello_m.cpp $<
	FTLC_CACHE=$(FTLC_CACHE) $(FTLC) $(FTLCFLAGS) $(BUILD)/hello_m.cpp -o $@
	$(BUILD)/ftlc-bind $@

$(BUILD)/mkfont: examples/mkfont.cpp include/ftlc_bind.hpp $(BUILD)/ftlc-bind | $(BUILD)
	FTLC_CACHE=$(FTLC_CACHE) $(FTLC) $(FTLCFLAGS) $< -o $@
	$(BUILD)/ftlc-bind $@

$(BUILD):
	mkdir -p $(BUILD)

test: all
	codesign -v --strict $(BUILD)/hello_objc
	codesign -v --strict $(BUILD)/hello_m
	codesign -v --strict $(BUILD)/mkfont
	$(BUILD)/hello_objc
	$(BUILD)/hello_m

clean:
	rm -rf $(BUILD)
