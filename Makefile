debug:
	clang -target arm64-apple-macos -g src/main.s -o bin/main.o

all: bin
	clang -target arm64-apple-macos src/main.s -o bin/main.o

run: all
	./bin/main.o

bin:
	mkdir -p bin
