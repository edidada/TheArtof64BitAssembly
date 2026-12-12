# listing15-6.mak
#
# nmake makefile for listing15-4 (NASM port) with a clean target

listing15-4.exe: listing15-4.obj c.cpp
	cl /nologo /O2 /Zi /utf-8 /EHa /Felisting15-4.exe c.cpp listing15-4.obj /link /LARGEADDRESSAWARE:NO

listing15-4.obj: listing15-4.asm aoa15lib.inc aoa15proc.inc aoa15data.inc
	nasm -f win64 -g -o listing15-4.obj listing15-4.asm

clean:
	-del listing15-4.obj
	-del listing15-4.ilk
	-del listing15-4.pdb
	-del listing15-4.exe