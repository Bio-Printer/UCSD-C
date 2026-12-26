# UCSD-C for UCSD Pascal II.0

A C compiler (a practical subset of C) that runs **on** the UCSD Pascal
II.0 P-System and produces P-code `.CODE` files. It is written in the same
subset, so it compiles itself: the P-System-built compiler is byte-identical
to the host-built one.

Start here when picking the project up in a new session.

## Volumes and disk images

The volumes (`volumes/NAME.zip`) and the boot disk images
(`Usefull_System_Disk_Images.zip`) are **not in the repository**: they are
downloads on the [Releases](https://github.com/Bio-Printer/UCSD-C/releases)
page, one release per volume (tag `vol-NAME`, e.g. `vol-UCSD-C`) and one for
the disk images (tag `disk-images`). This keeps the repository small: a
rebuilt volume replaces its old download instead of adding another copy to
the history. The listing of each volume, `volumes/NAME.txt`, stays in the
repository.

* `tools/getvolumes.sh [NAME ...]` downloads the volumes into `volumes/`.
* `tools/setup.sh` downloads the disk images by itself the first time.
* `tools/mkvolume.py` and the other `mk*.py` tools still write
  `volumes/NAME.zip`; after a rebuild, `tools/volrelease.sh NAME ...` uploads
  the volumes that changed (`--all` for every one; needs `gh` with push access).

## Repository layout

| Path | What |
|---|---|
| `ucsdc/*.c`, `tc.h`, `parse.h`, `gen.h` | the compiler: `main` (driver, `@FILE` batches), `util`, `types`, `pp` (preprocessor), `lex`, `psym`/`expr`/`decl`/`stmt`/`compile` (parser; `compile` is its pass, split from `stmt`), `ir` (intermediate file), `gen`/`genx` (P-code: emitter and object file / expressions; split so that each compiles in Z80 mode), `link` (linker, `-J` join) |
| `ucsdc/lib/*.c`, `libint.h` | the C library (joined into `TCLIB.OBJ`) |
| `ucsdc/include/*.h` | headers; `tcmsgs.txt` = the compiler's messages (TCMSGS.TEXT) |
| `tests/NAME.c` + `.expect` (+ `.keys`, `.wait`) | test/demo programs and their expected output |
| `examples/` | `shell.c` (a mini-shell built on `pexec()`: a program name without a volume is looked for on every disk on line, and when several have it the shell asks which; `CD #5` sets the prefix to unit 5's volume, `DIR [VOL:|#n:][PATTERN]` lists files with `*`/`=` and `?` wildcards, `TYPE` shows text files, `DELETE` deletes files (with wildcards it asks first), `WHEREIS` finds files on every disk and in every sub-volume, `VOLUMES` lists the disks, `COPY`/`MOVE`/`RENAME` (a copy keeps its kind and date), `MKDIR NAME [BLOCKS]` makes a sub-volume (`RMDIR NAME` removes it, asking first when it holds files; `DIR A` lists what is in it; COPY, MOVE and RENAME work in sub-volumes too) (a data file holding a volume of its own: its files are `VOL:A/NAME` or `VOL:/A/B/NAME`, which `fopen` and `remove` in every program take; a code file in one runs where it is: `A/PROG`, or a name on the path) and `CD VOL:/A` makes it the path for names without a volume (the prompt shows it, `BIGGY:/A> `, and `PWD`; `.` and `..` in any path; `COPY SRC` alone copies here); `COMMAND >FILE` / `>>FILE` / `<FILE` redirect a command's output / input and `A | B | C` pipe one program's output into the next (the shell's own commands and programs whose main has argc/argv, e.g. `DIR *.C | GREP TEST`; `.TEXT` files), its command line keeps the last 10 commands in `#4:SYSTEM.CMDS` (Up/Down) and is edited with Left, Right, Home, End, Insert, Delete; on BIGGY as SYSTEM.SHELL, which `S` at the Command: prompt runs) `memfree.c` (a program's free memory), `memmark.c` (`MEMMARK FILL`, run a program, `MEMMARK SCAN`: an estimate of that program's least free memory, from `memfill()`/`memgap()` in `psys.h`) and `args.c` (does what its `main(argc, argv)` arguments say: run it from the shell, e.g. `ARGS ADD 2 3`); on TCEXTRA |
| `volumes/` | **UCSD-C.zip** (UCSD-C in one volume, laid out like a Unix tree in sub-volumes: CC.CODE, TCMSGS.TEXT and MAKEFILE.TEXT (everything at once: `MAKE -f UCSD-C:MAKEFILE`) at the top, `INCLUDE/` the headers, `LIB/` TCLIB.OBJ, `OBJ/` (empty) the objects a rebuild makes, `SRC/` the sources -- `SRC/CC/` the compiler and `SRC/LIB/` the library, each with its MAKEFILE.TEXT; the compiler looks for them on `UCSD-C:`), **TOOLS.zip** (the tools written in UCSD-C, ready to run: VI.CODE, GREP.CODE, BINDERC.CODE ..., MAN.TEXT, and `SRC/` their sources, a sub-volume each -- `SRC/VI/`, `SRC/GREP/` ... -- with MAKEFILE.TEXT, and `OBJ/` for their objects), **TCEXTRA.zip** (demos, the shell and its examples, CMPCODE), **TCTESTS.zip** (the test programs; volumes of their own because a UCSD directory holds 77 files and their makefiles leave a NAME.OBJ per program) and **BIGGY.zip** (boot disk `Big_Disk.BLK` with UCSD-C ready to use; doubles need the v1.88 emulator's CSP 100..137); `*.txt` = file listings, a sub-volume's files as `A/NAME` |
| `ports/vi/` | **vi** (the BusyBox-derived tiny vi) ported to the P-System: modules `vi.h`, `vimain.c`, `viscreen.c`, `vitext.c`, `vicolon.c`, `vicmd.c`, `vipage.c` (still build on Linux) + `viucsd.c` (the P-System side); work in progress, see its README |
| `ports/binder/` | **binderc.c**: `BINDERC [FILE]`, the Pascal System's Binder (BINDER.CODE; its Pascal source is lost) in UCSD-C: puts your GOTOXY procedure into SYSTEM.PASCAL, byte for byte what BINDER makes (TOOLS:BINDERC.CODE) |
| `ports/cat/` | **cat.c**: `CAT [-AbeEnstTuv] [FILE ...]` from the shell -- every option of cat(1) except the long ones (-A -b -e -E -n -s -t -T -u -v, joined as `-bn`); no FILE or `-`: the standard input; `.TEXT`/`.C`/`.H` files as text, others as their bytes (TOOLS:CAT.CODE, source TOOLS:/SRC/CAT/CAT.C) |
| `ports/hexdump/` | **hexdump.c**: `HEXDUMP [-i] [FILE ...]` from the shell -- offset, 16 bytes in hex (two extra blanks after the 8th), the characters; `-i`: Intel Hex (16-byte records, extended linear address every 64 KB, end record) (TOOLS:HEXDUMP.CODE, source TOOLS:/SRC/HEXDUMP/HEXDUMP.C) |
| `ports/objcopy/` | **objcopy.c**: `OBJCOPY [-I ihex|hexdump] [-O binary] [INFILE [OUTFILE]]` -- HEXDUMP's output (either form) back into the bytes (offsets place them, gaps are zero filled, Intel Hex checksums checked) (TOOLS:OBJCOPY.CODE) |
| `ports/more/` | **more.c**: `MORE [-N] [-s] [-i] [+N] [FILE ...]` -- a screen at a time with a `--More--(NN%)` prompt (TOOLS:MORE.CODE) |
| `ports/less/` | **less.c**: `LESS [-NSiF] [+N] [FILE ...]` -- forwards and backwards through any size of file (a sparse index of line starts and 1 KB page reads), search, line numbers, several files, the console's scroll codes (emulator 2.04) (TOOLS:LESS.CODE) |
| `ports/man/` | **man.c** and **MAN.TEXT**: `MAN [-l] [-k WORD] [NAME ...]` -- the manual page (purpose, every option and key) of each program on TOOLS:; all the text is the one file MAN.TEXT next to MAN.CODE (a `%% NAME` heading per page; `tools/mkvolume.py` refuses to build TOOLS: when a program has no page), with a --More-- stop on the screen (TOOLS:MAN.CODE, TOOLS:MAN.TEXT) |
| `ports/sed/` | **sed.c**, **sedre.c**, **sed.h**: `SED [-nEsur] [-i[SUF]] [-e SCRIPT] [-f FILE] [SCRIPT] [FILE ...]` -- a stream editor: addresses, `{ } = a b c d D g G h H i l n N p P q Q r s t T w x y z :`, `s` flags g p N i w and `& \1 \n \U \L \u \l \E`, basic and extended (`-E`) regular expressions with groups and back references (a backtracking matcher), `-i[SUFFIX]` in place, `-s`; a line is cut at 499 characters (TOOLS:SED.CODE) |
| `ports/diff/` | **diff.c**: `DIFF [-iwbBqs] [-u|-U N|-c|-C N] FILE1 FILE2` -- normal, unified and context output, exit status 0/1/2, files of any size (it reads a window and looks 40 lines ahead for the lines they have in common: always a correct diff, not always the shortest) (TOOLS:DIFF.CODE) |
| `ports/wc/` | **wc.c**: `WC [-clmwL] [FILE ...]` -- lines, words, bytes, longest line, a `total` line, wild cards in the names (`WC *.C`) (TOOLS:WC.CODE) |
| `ports/lc/` | **lc.c**: `LC [-1xFsrSC] [VOL: | #n:][PATTERN ...]` -- the file names of a disk in columns (Plan 9's lc): sorted, down the columns, `-x` across, `-F` marks CODE files, `-s` sizes, `-S` by size; one a line into a file or pipe (TOOLS:LC.CODE) |
| `ports/echo/`, `head/`, `tail/`, `sort/`, `uniq/`, `tr/`, `cut/`, `tee/` | the text tools, as coreutils' (C locale): **echo.c** `ECHO [-neE]`, **head.c** / **tail.c** `-n`/`-c` with `-N` and `+N` (all but / the last N read the input twice), **sort.c** `-bdfinrsuc -t -k -o -S -T` (temporary runs merged four at a time when the lines do not fit), **uniq.c** `-cdDiu -f -s -w`, **tr.c** `-cdst` with classes, ranges, `\NNN`, `[c*N]`, **cut.c** `-b -c -f -d -s --complement --output-delimiter`, **tee.c** `-a`; wild cards in FILE names through the library's `forfiles()` (TOOLS:NAME.CODE; `docs/TOOLKIT.md`: what else to add) |
| `ports/make/`, `touch/`, `date/` | **make.c**: `MAKE [-f FILE] [-nqBi] [NAME=VALUE] [TARGET ...]` -- make(1): rules, pattern and suffix rules, variables (`= := += ?=`), `$@ $< $^ $? $*`, functions, `include`, `ifeq`/`ifdef`; built-in `%.OBJ` / `%.CODE` from `%.C` by CC; by the files' dates and times of day; the recipes are written into `#4:MAKEn.TEXT` and run by the shell after MAKE ends (pushed onto `#4:SYSTEM.BATCH`); **touch.c** `TOUCH [-c] [-d\|-t\|-r] FILE`, **date.c** `DATE [-r FILE] [+FORMAT]` (TOOLS:NAME.CODE) |
| `ports/patch/` | **patch.c**: `PATCH [-RsbClN] [-F N] [-pN] [-o OUT] [-i PATCHFILE] [FILE]` -- applies normal, unified and context diffs: hunks that moved (offset), fuzz up to 2, rejects in NAME.REJ.TEXT, `-R`, `-b`, hunks of up to 190 lines (TOOLS:PATCH.CODE) |
| `ports/grep/` | **grep.c**: `GREP [-i] [-n] PATTERN [FILES]` from the shell (no FILES: the standard input, `DIR | GREP .C`) -- a regular expression (`*` any characters as in file names, `. [] + ? ^ $`), case ignored unless `-i`, `-n` the lines without the pattern, `VOL:NAME:LINE: text`; FILES with wildcards on every disk unless a volume is named (TOOLS:GREP.CODE) |
| `pasm/` | **PASM, the P-code assembler, written in its own language**: `pasm.pasm` (the tables, MAIN), `pasmio.pasm` (the console, the files, the shell's command line), `pasmlex.pasm` (lines, tokens, names, expressions), `pasmgen.pasm` (instructions, directives, procedures, segments, the code file); `PASMDOC.TEXT` the language; `test/` HELLO, PTEST and ERRS.  `PASM NAME [CODE]` from the shell: two passes, a code file of one or more segments (`.PROGRAM`, `.SEGMENT`, `.MAIN`, `.PROC`, `.PARAM`, `.VAR`, `.GLOBAL`, `.EQU`, `.EXIT`, `.INCLUDE`; every II.0 mnemonic, short and long jumps through the jump table, XJP case tables, CXP by name).  On the system disk **U016.1_PCODE_ASSEM** (volume U016.1:, `tools/mkpasm.py`) with its sources, the examples and a makefile with which it rebuilds itself (`MAKE -f U016.1:MAKEFILE`); `tools/pasm.py` is the host's assembler, the reference: PASM on the P-System makes the same bytes, of itself too |
| `verify/` | UCSD-C Verify: `TCVERIFY.SCRIPT`, `cmpcode.c`, `rmfiles.c`, README; the content is on the volumes **TCVERIF.zip** (script, RMFILES) and **TCEXPCT.zip** (expected output of every test) in `volumes/` |
| `repro/` | engine bug repros (REAL compare, DEEPCXP: both fixed in the engine) |
| `tools/` | host tools (below) |
| `emulator/` | **the double CSPs on their own**: `NativeDouble.inc`, and how to add them to a Windows build (README); **the PC keys for vi**: `KEYS.md` (Page Up/Down, Home, End, Insert, Delete as one code each while a program sets `SYSCOM->expansion[1]` to `PX_KEYS`) |
| `Usefull_System_Disk_Images.zip`, `pascal.bin` | boot disk images, the Z80 loader |

## Tools (Linux; `tools/setup.sh` unpacks the disk images into `build/` and builds `build/run_verify` from the emulator beside this repository)

**Emulator version:** calls through function pointers compile to `CSP 138` (CALLI) by
default (see below), which the emulator implements from **version 1.91**
([UCSD-Pascal_Windows_Emulator](https://github.com/Bio-Printer/UCSD-Pascal_Windows_Emulator)).
`tools/setup.sh` builds the runner from a checkout of the emulator beside this repository
(`../UCSD-Pascal_Windows_Emulator`), or from `ENGINE_DIR=/path/to/UCSD-Pascal_Windows_Emulator`.

| Tool | Does |
|---|---|
| `runtests.py [name]` | compile each test with the host compiler, run it on the P-System, compare with `.expect` |
| `selfcompile.py [module]` | compile the compiler's modules on the P-System, link CC2.CODE, compare with the host build |
| `buildtc.py` | host build of CC.CODE from the modules (`build/tcmod/`) |
| `mkvolume.py` | build `volumes/` (UCSD-C, TCEXTRA, TCTESTS, TOOLS; the sub-volumes INCLUDE, LIB, SRC made on the host: `ucsdvol.Volume.new`) with FILES.TEXT listings of every file, the sub-volumes' too; a new tool is one line in its `TOOLS` table |
| `mkmaster.py` | build `build/MASTER.BLK` (MASTER: the master makefile, the original programs' makefiles in ORIG/, CODE/ for what they make) and `build/SOURCE.BLK` (an empty volume SOURCE:), reading the source disks of UCSD-Pascal-Volumes (`$VOLUMES`) for each program's `$I` files |
| `pasm.py SOURCE CODE [-I DIR]` | PASM, the P-code assembler, on the host: the reference for `pasm/` (PASM written in PASM), which bootstraps it |
| `mkpasm.py` | build `build/U016.1_PCODE_ASSEM.BLK` (volume U016.1:, `volumes/U016.1_PCODE_ASSEM.zip`): PASM.CODE (assembled by `pasm.py`), its sources, PASMDOC.TEXT, HELLO and PTEST, MAKEFILE.TEXT (PASM rebuilds itself) |
| `mkbiggy.py` | build `volumes/BIGGY.zip`: the boot volume BIGGY: with SYSTEM.SHELL (the UCSD-C shell); UCSD-C itself is only on UCSD-C: (`X UCSD-C:CC`; since BIGGY 1.15); only files that differ are written, so it is byte-identical to the reference `Big_Disk.BLK` of [UCSD-Pascal-Volumes](https://github.com/Bio-Printer/UCSD-Pascal-Volumes) (Filer and Editor that take NAME.C / NAME.H workfiles); SYSTEM.PASCAL, SYSTEM.C, SYSTEM.MICRO and SYSTEM.FILER from UCSD-SYSTEM-C (`$SYSTEMC`): BIGGY 1.29's systems make a new NAME.BAS a text file |
| `viscreentest.py` | vi's screen after every key against an earlier version's (Linux, a pseudo-terminal and a small terminal emulator): refresh may skip only what is unchanged |
| `vipagetest.py` | vi's paging on Linux: random sessions of the paged build with the file loaded lazily against the committed version |
| `viscrolltest.py` | vi on the P-System with the emulator's scroll codes (2.03) and without: the same screen after every key |
| `bindertest.py` | BINDERC against the real BINDER.CODE on the boot disk: the same SYSTEM.PASCAL |
| `redirtest.py` | the shell's `>`, `>>`, `<`, `|` (`freopen`, the library's `redirect.c`): output to a file, input from one, pipes of two and three programs, the pipe files gone afterwards, `\>` |
| `mantest.py` | MAN with the real MAN.TEXT: the list, a page, several, case, -k, a missing page, a bad option, the --More-- stop, a page into a file; every program on TOOLS: has a page |
| `sedtest.py` | SED against the host's GNU sed on the same text: 150 scripts (addresses, ranges, every command, s with its flags, both regular expression dialects, y, a i c, branches, hold space, -n -e -f -E -s -i, w, exit status) |
| `vipostest.py` | vi opens a text file where it was left (line and column, binary, in 6 bytes of the file's header page), that line in the middle of the screen; beyond the end, a bad magic, the rest of the header page kept |
| `viswaptest.py` | vi saves a file on the volume that holds VI.SWAP (the prefix volume): VI.SWAP is the file and 32 KB, so `:w` and `ZZ` find room; Big_Disk's SYSTEM.LIST (CR line ends, 146 KB): saved with CRs, 687G then Up, Page Up and the line in the middle, and it opens with a full screen (at most 4 `~` rows); no VI.SWAP left |
| `viaddrtest.py` | vi's `:` addresses as patterns (`:/pat/`): found in the window and beyond it, a range of two, and "Pattern not found" (nothing changed) when no line matches |
| `krunchtest.py` | KRUNCH and the shell's DIR -E, -S, -N: a disk with gaps krunched (DIR -S the largest first, -N by name) (the bytes of every file the same, the files one after another), the question answered N, KRUNCH -r of a volume with nested sub-volumes (each level krunched, inner first, no question) and KRUNCH -r * (every disk on line), then the boot disk krunched while SYSTEM.PASCAL and the shell run (the shell comes back, the Filer and S work) |
| `subvoltest.py` | sub-volumes: the shell's MKDIR (one inside another), CD into a path (kept after programs ran), DIR to a file there, WC and CAT on paths (`>B/COPY.TEXT`), TYPE, CD .., DELETE, refusals; on the host the inner directories and the copied text |
| `subvolxfertest.py` | the emulator's Options > Import / Export into and out of sub-volumes (2.07; `build/run_verify_new`): a Windows text file imported into `#5:/A/B` while the shell runs and TYPEd there, a file exported from `#5:/A` as Windows text, the sub-volumes listed |
| `growtest.py` | GROW and SHRINK (the library's `svresize`): a sub-volume grown where there is no room after it (moved, whole), in place, shrunk without and with the krunch it needs, refused below its files, SHRINK without a size (no free blocks left); GROW of one inside another that krunches the outer one first, and when that leaves too little, grows the outer one first (one and two levels, up to the volume and its disk image); GROW and SHRINK of the volume itself (its image follows: emulator 2.09, CSP 139); a bad size, a file; KRUNCH of a sub-volume; GREP, LC and WC wildcards in sub-volumes and on the shell's path; on the host the sizes and the files byte for byte (both modes) |
| `ccsubvoltest.py` | CC with sub-volumes: on the shell's path (CD) the source, its includes, objects (-C, -L) and an @batch file from the sub-volume, a path (`CC #9:A/PROG2`) whose `"y.h"` comes from its own sub-volume, a big source (GREP.C); the .OBJ files next to their sources, the .CODE files on the volume that holds the sub-volume, no TCTEMP left; copies of the files outside the sub-volume are syntax errors |
| `xsubvoltest.py` | X(ecute at the Command: prompt with a path into sub-volumes (BIGGY 1.26's OS, U134.4_OS_SOURCE_v1.13): `#5:A/HELLO`, `#5:/A/B/HELLO2`, `#5:\a\b\hello2`, `A/HELLO` on the prefix, an exact name, a name without a path as before; No file, not code (both modes) |
| `vicrtest.py` | a data file of lines that end in CR (a listing: UCSD-BASIC's NAME.LST): TYPE shows it, vi edits it with and without VI.SWAP (a prefix volume with no room for it) and writes it back with CRs; a binary file (a NUL before the padding) refused by both (both modes) |
| `visubvoltest.py` | vi on a file in a sub-volume inside a sub-volume (CD): dd dd ZZ saves it, the place kept in its header page (vi opens there again), VI.SWAP on the prefix volume and gone afterwards; the file (600 lines) is bigger than the Z80 window: loaded lazily and saved by its place (the library's SVAT segment; both modes) |
| `quicktest.py` | the normal regression test, one shell session: `make -f ucsd-c:/src/lib/makefile` (IDENTICAL), `hexdump -i system.list \| grep -n :10` (its 3 non-data lines), `lc \| wc`, `wc`, `cat \| grep -n \| wc`, `diff -u` + `patch`, vi `dd` `:w` `ZZ` (12 s; Z80 mode 5 min) |
| `keytest.py` | the emulator's keys in both modes: the keys-waiting count (2.04), the break key (2.05), ^S / ^Q (2.06) |
| `difftest.py` | DIFF: every output form for 16 pairs of files, simple ones equal to the host's diff, all of them applied by the host's patch to make FILE2; -i -w -b -B -q -s, binary files, the exit status |
| `wctest.py` | WC: every option, several files and the total, the standard input, a binary file; the numbers equal the host's wc |
| `lctest.py` | LC: the column layouts (down, across, one a line), -F -s -r -S, patterns, several patterns, a pipe to WC, the exit status |
| `texttest.py` | ECHO, HEAD, TAIL, SORT, UNIQ, TR, CUT, TEE: each command's output equals the host's coreutils' (LC_ALL=C) -- options, headers, wild cards, <FILE and pipes, SORT's keys and a sort through several temporary runs (-S), TEE's files; the errors, and a new file where >FILE is being written |
| `origtest.py [DISK ...]` | MASTER:/ORIG/MAKEFILE (`mkmaster.py`): each source disk of UCSD Pascal II.0 mounted in turn (MOUNT, emulator 2.14; the OS's on #5, then UCSD-C again), its programs compiled by PC -- SYSTEM.COMPILER, SYSTEM.PASCAL, SYSTEM.FILER, SYSTEM.LINKER, SYSTEM.EDITOR, L2, BASIC.COMPILER, BASICIO, PASCALIO, the seven utilities, ASMZ80, ASM11 -- each the host's PC's code file; then nothing to be done |
| `pasmtest.py` | PASM: the host's `pasm.py` on PASM itself, the examples and ERRS (its errors on their lines); on the P-System with U016.1 on #5: HELLO and PTEST print what they should, `PASM PASM P2.` is the host's PASM.CODE byte for byte, `PASM ERRS` the same errors on the same lines and no code file, `MAKE -f U016.1:MAKEFILE` after a TOUCH: PASM rebuilt by itself and the examples (the host's bytes), then nothing to be done (both modes) |
| `mastertest.py` | MASTER:MAKEFILE: everything, new and original, each part's volume mounted first (UCSD-C's makefiles, TCEXTRA, TCTESTS, SYS-C, PASCALC, BASIC, BASIC2, U016.1 (PASM), the originals); then again: nothing compiled (about 9 minutes in P-Code mode with Harvard Mode) |
| `maketest.py [--pascal]` | MAKE, TOUCH, DATE and files' times of day on BIGGY (SYSTEM.C, or SYSTEM.PASCAL) with the emulator's clock set by the script (2.13 `VERIFY_HOSTCLOCK`, `CLOCK`): what is made and when, `-q -n`, a `-` recipe, functions, DIR's times, DATE's formats, TOUCH's `-d -t -r`, the times on the disk; then a program of two modules made with CC, one touched and only it compiled again |
| `patchtest.py` | PATCH: the host's diff in all five forms applied (FILE2 results), displaced and fuzzy hunks, -R -b -o -C, names from headers, -p1 with two files, the standard input, a failing hunk |
| `objcopytest.py` | OBJCOPY: HEXDUMP's output in both forms turned back into the files (binary, over 64 KB, a short last line of text), a gap, a bad checksum, errors |
| `pagertest.py` | LESS and MORE: the screen read after every key (j k SPACE b G g Ng / ? n d u, the wheel, PgDn, -N -S, wrapped lines, a pipe, <FILE, :n :p; more's prompt, SPACE, RETURN, d, /, -10, q) |
| `hexdumptest.py` | HEXDUMP, its output redirected into files read back from the disk image: the dump layout, Intel Hex (read back by the host's objcopy), binary and text files, one over 64 KB, several files, stdin, a pipe, errors |
| `cattest.py` | CAT from the shell: every option against the host's cat on the same bytes (text files with tabs and control characters, a binary file, several files, standard input, a pipe, errors) |
| `greptest.py` | GREP from the shell: case, `-i`, regular expressions, wildcards on every disk or one volume, line numbers across pages |
| `alltest.py` | UCSD-C:MAKEFILE.TEXT from the shell: one makefile whose recipes run the MAKE of UCSD-C:/SRC/CC, UCSD-C:/SRC/LIB, TOOLS:/SRC, SYS-C: (UCSD-SYSTEM-C's, #13) and PASCALC:/SRC (#10); the compiler, library, tools, SYS-C:SYSTEM.C and PC.CODE identical to the shipped ones, every object in UCSD-C:/OBJ or TOOLS:/OBJ (`-O`), none among the sources or on the prefix volume; then all up to date |
| `shellalltest.py` | the way a user starts a total rebuild: `S` at the Command: prompt, then `make -f ucsd-c:makefile` in the shell; the same checks as `alltest.py`, and the tracked least free memory with the lowest passes |
| `findtest.py` | which disk CC takes `#include` files and a batch file's sources from (copies on several disks; the including file's disk, the prefix, an error) |
| `fulltest.py` | a file CC writes that does not fit on its disk: the link onto a disk without room for the code file and a compile whose TCTEMP.TEXT does not fit on the prefix each stop with message 118 (the file's name), and the file goes (no short one is left that looks whole); the same link onto a disk with room works (both modes) |
| `pexectest.py` | `pexec()` with the mini-shell (needs BIGGY 1.11; pexec itself works from 1.10): a program started from the shell has exactly the free memory it has from X(ecute; exit statuses, errors; the shell's CD, DIR, TYPE, DELETE, WHEREIS, VOLUMES, COPY, MOVE and RENAME, its command history and line editing; `S` at the Command: prompt |
| `voltest.py` | on the volumes, from the shell: the makefiles of UCSD-C:/SRC/LIB, UCSD-C:/SRC/CC (then up to date), TCEXTRA: and TCTESTS: (`-B`), CMPCODE checks; reports least free memory |
| `mkverify.py`, `tcverify.py [native\|z80]` | build / run the UCSD-C Verify pack (`TCV_MAX=seconds` for Z80 mode) |
| `vitest.py [--build]` | `ports/vi`: the same 60-command editing session on Linux and on the P-System (from the shell), and shorter ones (dG, dgg; u and u again after many kinds of change); the saved files must be identical. `--build`: `@TOOLS:/SRC/TOOLS` (P-Code mode, Harvard layout) must make TOOLS:VI.CODE byte for byte |
| `modes.py prog.c` | run a program in Z80 and P-Code mode and compare (engine bug hunting) |
| `pdis.py FILE.CODE` | P-code disassembler |
| `pcensus.py FILE.CODE\|VOL.BLK` | static P-code census: instructions, and the inline constants/tables (`LSA LPA LDC XJP`), `--check` validates every jump target, `--selfpatch` lists the old self-modifying indirect calls |
| `ostest.py` | `#pragma system` (an operating system laid out as SYSTEM.PASCAL; [UCSD-SYSTEM-C](https://github.com/Bio-Printer/UCSD-SYSTEM-C)): the code file's procedures, lex levels and data, then booted in place of SYSTEM.PASCAL (both modes) |
| `f12test.py` | test the double (8-byte floating point) CSPs 100..137 (P-Code mode; see `docs/DOUBLES.md`) |
| `pchunk.py [SIZE ...]` | the compiler's least free memory (emulator-tracked, every @BUILD and @LIBS command) against PCHUNK, the block size of its permanent pool (`util.c`) |
| `ucsdvol.py` | read/write UCSD volume images (`ls`, `get`, `put`, `rm`, `new`) |
| `psys.py`, `tcrun.py`, `selfhost.py` | library code used by the above |

Host compiler: `build/tc [-c] [-z] [-I dir] [-L lib.obj] [-o out] files` (built from
`ucsdc/tc.c` by `tcrun.build_tc()`). Environment: `PSYS_MODE=z80|native`,
`VERIFY_RECLAIM=1` (P-Code mode with the Z80 interpreter's memory reclaimed),
`UCSDC_MAP=1` (linker prints procedure addresses).

Before committing a compiler change, run: `runtests.py`, `selfcompile.py`,
`mkvolume.py` + `voltest.py`, `mkverify.py` + `tcverify.py`,
`pexectest.py`.

## On the P-System

`X(ecute UCSD-C:CC` (the compiler is CC.CODE on UCSD-C:), then at "Compile what file?":
`NAME` (compile NAME.C, or NAME.TEXT, and link), `-C NAME`, `-L OUT=A,B`,
`-J LIB=A,B` (join objects into a library; `OUT.` with a dot at its end is that name
exactly, `-L SYS-C:SYSTEM.C.=SYSC`), `@FILE` (commands from FILE.TEXT);
`-Z NAME` and `-Z -C NAME` are `NAME` and `-C NAME` with `-z` (below); `-O DIR` sends
the objects of the commands after it into DIR.  Options start with `-` (they were `/`
until a path could start with one); `-c` and `-C` are the same.
The same commands can be given as arguments instead, e.g. from the shell
`cc @build @libs` or `cc -z hanoi sieve`: options and the word after them make
one command, they run in turn without a prompt, and the first that fails stops CC
(exit status 1).
Sources are `NAME.C`, headers `NAME.H` (UCSD text format, text kind).
Which disk a file comes from: a source, `#include` file or `@FILE` named with a
volume (`TOOLS:/SRC/VI/VI.H`, `#5:X.C`) only from there; named without one, CC reads every
disk's directory: on one disk only, that one; on several, the one on the disk of the
file that names it (the including file, the `@FILE`), else the prefix volume's, else
an error that lists the volumes (`findfile` in `pp.c`, code segment DIRS;
`tools/findtest.py` tests it).  Headers: `<x.h>` comes from UCSD-C:/INCLUDE first,
`"x.h"` from the including file's sub-volume first and UCSD-C:/INCLUDE last; the library
is UCSD-C:/LIB/TCLIB.OBJ (unless the prefix or boot volume has a TCLIB.OBJ); the names in
an `@FILE` in a sub-volume are looked for beside it first.  A file in a sub-volume named
with its volume (a header, an object CC writes or the linker reads) is opened by the
sub-volume's place, found once (`placeopen`, `svfopen`), not through the library's path
code and a 2 KB directory each time.
From the shell, MAKE (TOOLS:) rebuilds with makefiles, each compiling only the modules whose source or headers changed: `MAKE -f UCSD-C:/SRC/CC/MAKEFILE` the compiler (UCSD-C:CC2.CODE), `MAKE -f UCSD-C:/SRC/LIB/MAKEFILE` the library (UCSD-C:/LIB/TCLIB2.OBJ); `MAKE -f TOOLS:/SRC/MAKEFILE` links every tool onto TOOLS:; `MAKE -f UCSD-C:MAKEFILE` runs those three, `SYS-C:MAKEFILE` (the operating system in C, SYS-C:SYSTEM.C, from UCSD-SYSTEM-C's SYS-C: volume) and `PASCALC:/SRC/MAKEFILE` (the Pascal compiler in C, PASCALC:PC.CODE, from UCSD-Pascal-compiler-written-in-C's PASCALC: volume, laid out as UCSD-C: is), each a `$(MAKE) -f` recipe (the objects go into UCSD-C:/OBJ, TOOLS:/OBJ ... with `-O`; a link longer than the shell lets a program have MAKE runs as `CC @#4:MAKEnRk`, a CC batch file it writes); `MAKE -f TCEXTRA:MAKEFILE` and `MAKE -f TCTESTS:MAKEFILE` the programs there.  CC's own batch files (`CC @FILE`: a command a line, `@OTHER` runs another) still work.

**Everything at once, the original programs too: the volume MASTER:** (`tools/mkmaster.py`: `build/MASTER.BLK`, with `SOURCE.BLK`, an empty volume SOURCE:).  With BIGGY on #4, UCSD-C on #5, MASTER on #9, TOOLS on #11 and every other image in the same folder on the PC (UCSD-Pascal-Volumes' BLK_format), `MAKE -f MASTER:MAKEFILE` runs each part's makefile -- UCSD-C's, TCEXTRA's, TCTESTS', SYS-C's, PASCALC's, BASIC's (BC), BASIC2's (B2), U016.1's (PASM, the P-code assembler, rebuilding itself) -- after mounting its volume (`MOUNT #12 SYS-C`: the tool MOUNT, emulator 2.14's CSP 140, gives a unit another image by its name), and then `MASTER:/ORIG/MAKEFILE`: each source disk of UCSD Pascal II.0 mounted on #10 in turn (the OS's on #5: its `$I` names #5:; UCSD-C again after it), and its own makefile there (`MASTER:/ORIG/U132A` ...: a makefile cannot look at a disk not yet on line) compiles its programs with PC, the Pascal compiler in C, into MASTER:/ORIG/CODE: SYSTEM.COMPILER, SYSTEM.PASCAL, SYSTEM.FILER, SYSTEM.LINKER, SYSTEM.EDITOR (its `$I SOURCE:` names: its sources copied onto SOURCE: first), L2, BASIC.COMPILER, BASICIO, PASCALIO, the seven utilities of U138.3, ASMZ80 and ASM11 -- each the code file the host's PC makes (`origtest.py`).  Not made: the interpreters and BIOSes (assembly, U120), which the assembler and the linker make by answering their questions.

## Calls through function pointers (`-z` / `-Z`)

A call through a function pointer (`f(x)` with `f` a variable; `qsort`, `bsearch` and
`printf`'s floating-point formatting do it) is compiled to `<arguments>; <function value>;
CSP 138` (CALLI): the engine pops the function value (`seg | proc << 8`) and does what
`CXP seg,proc` would. Nothing is written into the instruction stream, so the code can live in
a separate instruction space. CALLI is in the native P-Code engine from version 1.91; in Z80
mode the engine's coprocessor (version 1.93) does it too.

`-z` (host) or `-Z` (P-System) generates the earlier sequence instead, which stores the
function value into the operands of a following `CXP` at run time. That works everywhere,
Z80 mode included. Everything linked into a program must be built the same way, the library
too: the tools build it twice (`tclib.obj`, and `tclibz.obj` with `-z`), `tcrun.py` picks
`-z` and `tclibz.obj` when `PSYS_MODE=z80` or `UCSDC_Z80CALLS=1`, and the shipped volumes
(UCSD-C:TCLIB.OBJ, the TCEXTRA: programs) are built with `-z` so that they work in both
modes. A program built without `-z` that calls through a function pointer and runs in Z80 mode
on an engine before 1.93 does not stop: it gives wrong results. From 1.93 it runs correctly
(`UCSDC_Z80CALLS=0` makes `tcrun.py` test exactly that in Z80 mode).

## setjmp and longjmp

`<setjmp.h>`: `setjmp(env)` saves its own call's mark stack control word (the caller's
frame, segment, return address and stack depth) in `jmp_buf env`; `longjmp(env, val)`
returns from that setjmp call again with `val` (1 for 0), out of any number of calls and
segments. It gives back the segments of the functions it leaves (their reference counts
in INTSEGT, and in the engine's Harvard layout their code), as their returns would have.
The function that called setjmp must not have returned. Works in Z80 and P-Code mode,
with and without reclaimed memory and the Harvard layout; `tests/setjmp.c`, and
docs/DESIGN.md for how.

## Status (September 2026)

* Self-hosting, byte-identical, in P-Code mode and in **Z80 mode** (Z80 mode
  has 3,915 words less memory, and is the tightest).  GEN.C outgrew it
  (the Compiling pass ran out of stack in Z80 mode, and in P-Code mode
  without reclaimed memory), so it is split into `gen.c` and `genx.c`;
  `PSYS_MODE=z80 voltest.py` runs the makefiles of the compiler, the library, the demos and the tests in Z80 mode.
* Least free memory (SP - NP at every P-code instruction, tracked by the
  emulator: Options > Track Least Free Memory, run_verify
  `VERIFY_LOWWATER`) in Z80 mode (the normal layout; the same in P-Code
  mode without reclaim).  **A total rebuild started the way a user does it
  -- the shell (`S` at the Command: prompt), then `cc @all`: the compiler,
  the library, vi and grep -- has 2,909 words free at the least** (was 589;
  `tools/shellalltest.py`): compiling vi's VICOLON.C, then linking CC2.CODE
  2,918, compiling VITEXT.C 2,925, VIPAGE.C 3,046 and VICMD.C 3,097,
  preprocessing the vi modules 3,322, the compiler's own LINK.C 3,494, EXPR.C
  and PP.C 3,545, the library's STDIO.C 3,836.  (From X(ecute, not the
  shell, 92 words more.  `PSYS_MODE=z80 tools/shellalltest.py`, 15 minutes,
  gives the same figures in Z80 mode itself.)
  Before that work, every @BUILD and @LIBS command from X(ecute had 2,713
  words (STDIO.C), `cc @build @libs` from the shell 2,573; the tools were
  not counted, and they were the worst: VICMD.C 589.  The Filer, setting the
  prefix, has 1,993 -- which is why shellalltest.py does not set it.)
  With reclaimed memory, 3,915 words more.  CC's "N
  bytes free" after each pass is that pass's least (`memleast()` in
  psys.h, emulator 1.99; elsewhere the free memory at the pass's end), so
  the least of them is the status bar's figure (in words: half); `voltest.py` prints both.
  A compile's line is `NAME  N bytes free  Compiling  N bytes free  Generating code  N bytes
  free  N lines/s` (the lines of the source and its headers, over all three passes), a
  link's ends in `N bytes free  N bytes/s` (its segments' bytes); the rates need the clock
  (TIME: the emulator's Options > Host clock, VERIFY_HOSTCLOCK in a Verify run) and are left
  out without it.
  What took the memory, and what was done in the last round (a code segment
  is in memory as long as one of its functions runs, so the segments of
  main(), of the parser and of the pass count in full at every point, and a
  segment loaded at the deepest point of an expression counts there):
  - `fmtfix` (printf/scanf formats) was called for every call of a
    variadic function, which loaded the 2.3 KB segment REALLIT just to
    find that the name was not printf: at the deepest point of an
    expression that was the least free memory of most vi modules.
    `fmtfam` says first (in PARSE); fmtfix is in PARSE too (530 bytes: it was
    the small segment REFSCAN until the library's SVAT took the last of the
    ten segments a code file may have).
  - the case labels of a switch were two tables in the parser's heap that
    doubled at 64 cases (vi's do_cmd has 100+).  They go to the intermediate
    file as they come (record C) and the code generator collects them for
    the S record; the parser keeps only the values, in chunks, for the
    duplicate check.
  - `statement()` is smaller: for, do, switch, case labels, goto and labels
    are functions of their own, a block that is the body of an `if`, loop
    or switch is parsed by `compound()` directly (it was `statement()` ->
    `compound()`), and `case X:` / `default:` / `label:` go round the
    parser's loop instead of calling `statement()`, so a run of 12 case
    labels is no longer 12 stack frames.
  - `struct Node` is 16 bytes (was 24), so the expression pool (nodes and
    strings until the end of the statement) is 1,600 bytes in the Compiling
    pass (was 2,000; peak over the compiler, library, tools, demos and
    tests 1,308) and 1,900 in the code generator (was 2,400; peak 1,522).
    `castexpr` is part of `unary`, and the rest of `?:` is its own function:
    two frames fewer for every level of parentheses.
  - the linker allocated the code buffer (the largest procedure) and the
    entry code before pass 2, which reads past the code it does not need,
    and opened the object files with them in memory: 1,807 -> 2,934 words
    for linking CC2.CODE.
  - cold code left the always-resident segments: `linkall` and `linkcmd`
    (the -L and -J commands) are in LINK, `message` (reads TCMSGS.TEXT) in
    CINIT, the double and long-constant conversions in REALLIT: 1.7 KB.
  - the preprocessor keeps a macro in one block (name and body after a
    6-byte record) and collapses blanks in bodies (vi.h pads its 70
    accessor macros); `findfile`/`fileunit` read a directory block by block
    (2 KB less stack at an #include); the symbol hash tables are 32 entries
    (were 128).
  - nothing a program is built from changed: `compileend` writes a
    module's variables in the order the old 128-entry symbol table gave
    (any HSIZE dividing 128), so TCLIB.OBJ and every code file of TCEXTRA,
    TCTESTS and BIGGY are byte for byte the ones shipped before; only
    CC.CODE, VI.CODE and the sources (TCSRC, TOOLSRC) are new.
  - vi.h includes `vipage.h` and `limits.h` before its 150 macros: opening
    a file needs 1,000 words of the OS's stack, and the preprocessor's least
    free memory was there.
  Earlier rounds:
  - the Compiling pass's heap is mostly the declarations a file uses
    (symbols, types, fields), held in blocks of PCHUNK bytes (util.c):
    `tools/pchunk.py` measures the least against PCHUNK (448 now; rerun
    it when the sources change).  The 35 runtime helpers (`__divi`,
    `__lmul` ...) are declared when first needed, not in every module.
    A symbol is 14 bytes (was 18 and a link-name string for a static
    function, which is now made when written), a type 12 (was 22: what
    only one kind of type uses shares a place, the small fields are
    flags): about 667 words more in every Compiling pass.
  - the code generator's buffers are sized for 1.5 times the largest
    procedure in the compiler, library, demos and tests (tc.h: MAXCODE
    3000 bytes, MAXLABEL 200, MAXFIX 250, MAXREL 320; the switch case
    table is allocated per switch).
  - files CC opens between passes (does NAME.C exist, the @FILE batch)
    are opened inside a heap mark of their own; their buffer used to sit
    unused under every pass (about 300 words).
  - the linker gives back its reference lists (what each procedure uses:
    about 1,950 words for CC2.CODE) once it knows what to link, before it
    writes the code (`pmark`/`prelease`, util.c).
  - the end of the Compiling pass (`compileend`: the module's variables,
    closing the intermediate file) runs in segment CINIT after PARSE has
    been left: with the heap at its largest, PARSE's 19 KB of code was
    still resident only for it.
  - real constants are converted by the preprocessor (`realtoken`,
    segment REALLIT): it writes each as `` `HHHHHHHHSDIGITSeEXP` `` (the
    float image in hex, S or L, the text a double is made from), so the
    compiling pass no longer loads REALLIT for a constant deep in an
    expression.
  - the linker's procedure record is 12 bytes (was 16: the count of
    references is the first word of their list, the flags are bits), and
    a static procedure's name is kept without its MODULE' (the module
    names are kept once): about 840 words more when it links CC2.CODE.
  - the linker keeps its procedure and variable tables in blocks of 64
    pointers: a doubling table freed the old one, and when the compiler
    passed 512 procedures that cost about 1,500 words.
  - STMT.C's pass and set-up moved to `compile.c`; GEN.C is `gen.c` and
    `genx.c` (unsplit, it ran out at 347 words).
* The Z80 interpreter on the boot disk has no SIN/COS/EXP/ATAN/SQT/LOG/LN
  (assembled with NOFPT): before engine 1.93 `math.h` functions stopped there
  with "Unimplemented instruction"; from 1.93 the engine's Z80-mode
  coprocessor does them (and the doubles and CALLI), as in P-Code mode.
* Memory techniques in use: per-pass heap (MARK/RELEASE, free list set aside
  across a pass), pass-only tables allocated per pass, shared function types,
  parameter names kept apart (`pnames`), header declarations kept only when
  used (`scanrefs` Bloom filter), prototypes declared under `#pragma segment`
  so calls within a segment are 2-byte CGPs (linker checks: message 116).
* `#pragma system` compiles a module as an operating system in SYSTEM.PASCAL's
  layout (lex level 0 procedures, statics as the outer block's globals,
  Pascal-style function results; `docs/DESIGN.md`).  The II.0 operating system
  written this way is [UCSD-SYSTEM-C](https://github.com/Bio-Printer/UCSD-SYSTEM-C).
* Limits: 10 segments per program (1 + 7..15), 77 files per UCSD directory.
* **8-byte doubles** (`double`, `long double`; P-Code mode, and Z80 mode
  from engine 1.93):
  IEEE binary64 via the engine's CSP 100..137 — see `docs/DOUBLES.md`.
  `float` stays the 4-byte REAL; unsuffixed constants are float, `1.5L` double.

## Ideas not done yet

* More code-size work in the code generator (e.g. 1-byte global operands).
* A "Verify UCSD-C" item in the emulator's menu (sketch in `verify/README.md`).
