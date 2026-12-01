
BUILDDIR=build
SLANG_ROOT ?= ../sauce-os
SLANG_BUILD=${SLANG_ROOT}/build
SLANGC := $(SLANG_BUILD)/x86/apps/compiler.exe
LDFLAGS ?= --dynamic-linker /lib64/ld-linux-x86-64.so.2

.PHONY: all
all: ${BUILDDIR}/day01.exe

.PHONY: test format
test: all
	pytest -v test_days.py

format:
	$(SLANG_BUILD)/x86/apps/format.exe --in-place **/*.slang

${BUILDDIR}/day%.exe: ${BUILDDIR}/day%.o ${SLANG_BUILD}/x86/libslangrt.so ${SLANG_BUILD}/slangrt_main.o ${SLANG_BUILD}/x86/libbase.so
	ld ${LDFLAGS} -o $@ -L ${SLANG_BUILD}/x86 -rpath ${SLANG_BUILD}/x86 /usr/lib/crt1.o /usr/lib/crti.o $< ${SLANG_BUILD}/slangrt_main.o -lbase -lslangrt -lm -lc /usr/lib/crtn.o

${BUILDDIR}/day%.o: ./%/main.slang ${SLANG_BUILD}/x86/libbase.json | ${BUILDDIR}
	$(SLANGC) -Wunused --backend-x86 --add-import ${SLANG_BUILD}/x86/libbase.json -o $@ $<

${BUILDDIR}:
	mkdir -p ${BUILDDIR}

.PHONY: clean
clean:
	rm -rf ${BUILDDIR}
