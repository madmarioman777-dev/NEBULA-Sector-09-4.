AS      = ca65
LD      = ld65
BUILD   = build
TARGET  = $(BUILD)/nebula-sector-09.nes
OBJECTS = $(BUILD)/main.o

.PHONY: all clean
all: $(TARGET)

$(BUILD):
	mkdir -p $(BUILD)

$(BUILD)/main.o: src/main.s | $(BUILD)
	$(AS) -g -o $@ $<

$(TARGET): $(OBJECTS) nes.cfg
	$(LD) -C nes.cfg -o $@ $(OBJECTS)

clean:
	rm -rf $(BUILD)
