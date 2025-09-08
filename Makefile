# Makefile for heap_dumper project

# Variables
JAVA_SRC = HeapDump.java
JAR_NAME = heap_dumper.jar
CLASS_NAME = HeapDump
JAVA_BUILD_DIR = java_build

# Default target
.PHONY: all
all: buildJar

# Create Java build directory
$(JAVA_BUILD_DIR):
	mkdir -p $(JAVA_BUILD_DIR)

# Compile Java source to JAR
.PHONY: buildJar
buildJar: $(JAVA_BUILD_DIR)
	javac -d $(JAVA_BUILD_DIR) $(JAVA_SRC)
	cd $(JAVA_BUILD_DIR) && jar cfe ../$(JAR_NAME) $(CLASS_NAME) *.class
	@echo "JAR file created: $(JAR_NAME)"

# Clean build artifacts
.PHONY: clean
clean:
	rm -rf $(JAVA_BUILD_DIR)
	rm -f $(JAR_NAME)
	rm -rf heap_dump
	rm -f *.hprof
	@echo "Build artifacts and heap dumps cleaned"

# Build Ballerina project (depends on buildJar)
.PHONY: build
build: buildJar
	bal build

# Run Ballerina project (depends on buildJar)
.PHONY: run
run: buildJar
	bal run

# Run the JAR file directly
.PHONY: runJar
runJar: buildJar
	java -jar $(JAR_NAME)

# Help target
.PHONY: help
help:
	@echo "Available targets:"
	@echo "  buildJar  - Compile HeapDump.java to a JAR file"
	@echo "  build     - Build Ballerina project (depends on buildJar)"
	@echo "  run       - Run Ballerina project (depends on buildJar)"
	@echo "  runJar    - Run the JAR file directly"
	@echo "  clean     - Remove build artifacts"
	@echo "  help      - Show this help message"
