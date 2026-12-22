# Linux Kernel Coding Style, with Vim

Beginner-friendly notes and a ready-to-use Vim configuration for writing C in the Linux kernel coding style.

## What's Inside

| File | Description |
| :--- | :--- |
| [`Kernel_Coding_Style_Guide.pdf`](Kernel_Coding_Style_Guide.pdf) | 12-page guide covering 22 kernel C style topics, a starter `hello.c` kernel module + `Makefile`, Vim setup cheatsheet, checking tools, and a pre-patch checklist. |
| [`vimrc`](vimrc) | Minimal Vim configuration for 8-column tabs, 80-column textwidth, kernel-style `cinoptions`, whitespace/style mistake highlighting, `checkpatch.pl` and `clang-format` mappings, and optional auto-closing brackets. |

## Quick Setup (Vim)

Use full Vim (not `vim-tiny`; on Ubuntu run `sudo apt install vim`). Back up your existing config first:

```bash
cp ~/.vimrc ~/.vimrc.bak   # if you already have one
cp vimrc ~/.vimrc
```

### Handy Mappings & Commands

| Key / Command | Action |
| :--- | :--- |
| `\c` | Run `scripts/checkpatch.pl --no-tree --strict --file` on the current saved file (inside a kernel tree) |
| `\f` *(visual selection)* | Format selected lines with `clang-format` (requires `clang-format` and a `.clang-format` file in the tree) |
| `:StripWS` | Remove trailing whitespace (range-capable; defaults to the whole file) |
| `F2` | Toggle auto-closing brackets on/off |

## What the Guide Covers

Topics 1–4 are the best starting point for beginners:

1. Indentation & tabs (8-column tabs, early returns, `switch`/`case` alignment)
2. Long lines and strings (80-column target, unbroken user-visible strings)
3. Braces, 4. Spaces, 5. Naming, 6. Typedefs, 7. Functions, 8. `goto` and cleanup
9. Comments & kernel-doc, 10. Return values, 11. `bool`, 12. Allocating memory
13. Macros & enums, 14. `inline`, 15. Printing messages, 16. Reference counts
17. Existing kernel macros, 18. Conditional compilation, 19. Avoiding crashes
20. Inline assembly, 21. Kconfig files, 22. No editor modelines in source files
- Plus a small practice module (`hello.c` & `Makefile`), Vim setup table, `checkpatch.pl`/`clang-format` commands, and a pre-patch checklist.

These notes are based on the [official Linux kernel coding style](https://www.kernel.org/doc/html/latest/process/coding-style.html)—always check the upstream doc if anything differs.

## Licensing

This repository uses a dual-license setup suited for teaching materials and code:

| Content | License | File |
| :--- | :--- | :--- |
| `Kernel_Coding_Style_Guide.pdf` (guide & prose) | **CC BY 4.0** (Creative Commons Attribution 4.0 International) | [`LICENSE-DOCS`](LICENSE-DOCS) |
| `vimrc` (Vim configuration) | **MIT License** | [`LICENSE-CODE`](LICENSE-CODE) |
| Embedded `hello.c` example module (PDF p. 10) | **GPL-2.0-only** (as marked by its SPDX header and `MODULE_LICENSE("GPL")`) | See snippet |

### How to Credit (CC BY 4.0)

You are free to share, teach, adapt, and redistribute the guide—even commercially—as long as you give appropriate credit, link to the license, and indicate if changes were made:

> "Linux kernel coding style, with Vim" by Dax Patel (<https://github.com/dax-builds/linux-kernel-coding-style-vim>), licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).

## Note for Learners

Always test practice kernel modules like `hello.ko` inside a virtual machine—a faulty module can freeze your host system.
