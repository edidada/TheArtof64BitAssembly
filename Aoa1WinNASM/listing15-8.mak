# listing15-8.mak
#
# nmake makefile for listing15-7 (NASM port)

listing15-7.exe: listing15-7.obj c.cpp
	cl /nologo /O2 /Zi /utf-8 /EHa /Felisting15-7.exe c.cpp listing15-7.obj /link /LARGEADDRESSAWARE:NO

listing15-7.obj: listing15-7.asm
	nasm -f win64 -g -o listing15-7.obj listing15-7.asm

clean:
	-del listing15-7.obj
	-del listing15-7.ilk
	-del listing15-7.pdb
	-del listing15-7.exe