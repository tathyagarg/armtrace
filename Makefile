OBJS := obj/main.o obj/strings.o

LDFLAGS = -lSystem -syslibroot `xcrun -sdk macosx --show-sdk-path` -e _start -arch arm64

all: main

obj/%.o: src/%.s
	clang -o $@ -c $<

main: $(OBJS)
	ld -o bin/main $(LDFLAGS) $(OBJS)
