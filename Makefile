
SRCS = $(wildcard source/*.asm)
OBJS = $(patsubst source/%.asm, bin/obj/%.obj, $(SRCS))

bin/main.exe: $(OBJS)
	@if not exist bin mkdir bin
	gcc $(OBJS) -o $@

bin/obj/%.obj: source/%.asm
	@if not exist bin\obj mkdir bin\obj
	nasm -f win64 $< -o $@

clean:
	del /Q source\*.obj bin\main.exe