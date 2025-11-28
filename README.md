## Overview

This repository is a thin wrapper to edit and build a single deal.II test at a time. The file `snippet.cc` is expected to be a symlink pointing at a test in a deal.II source tree (e.g., `/path/to/dealii-source/tests/.../some_test.cc`). The CMake configuration:
- Resolves `snippet.cc` to its real location and adds that directory to the include path.
- Fails early if `snippet.cc` is missing and tells you which helper scripts to run.
- Warns if the configured deal.II path does not belong to the same source tree as the snippet.
- Copies the `.clang-format` from the snippet’s source root into this repository if present.

You primarily interact with the helper scripts in `scripts/`.

## Script quick start

- `scripts/work_on_test.sh <path/to/test.cc> [options]`  
  Link `snippet.cc` to an existing test, optionally encoding solver options in the expected output filename. Also records the expected output file name in `.dealii_output_file` and opens the snippet directory in VS Code. Use this when working on an existing test in place.

- `scripts/copy_test.sh <path/to/original.cc> <path/to/new.cc> [options]`  
  Copy an existing test to a new file, touch the corresponding output, stage both, record the output path, and link `snippet.cc` to the new test. Use this to branch off a test while keeping outputs tracked.

- `scripts/copy_output.sh`  
  Copy `./output` from the current directory into the path stored in `.dealii_output_file`, stripping any `JobId` lines. Run this after a test produces the desired output to update the expected/golden file.

- `scripts/touch_test.sh <path/to/test.cc> [options]`  
  Touch (create if absent) a test and its derived output file, stage them, record the output path in `~/.dealii_output_file`, and link `snippet.cc` to the test. Lightweight initializer if you just need stub files.

- `scripts/fix_golden_outputs.sh [options] [LastTest.log]`  
  Parse `LastTest.log` for DIFF failures and interactively (or non-interactively with `--yes`) copy result files over their golden counterparts. Supports `--dry-run` and explicit log selection with `-f`. Run this from inside the deal.II build tree (where `LastTest.log` lives), not from this snippet repo.

- `scripts/newdocentry.sh "<message>" [major|incompatibilities|minor]`  
  Create a news entry in `doc/news/changes/<type>/`, wrapping the message and stamping with your name/date, then stage the file. Run this inside the deal.II source/build tree; it is kept here as a convenience utility.

## Typical workflow

1) Ensure `DEAL_II_DIR` (or `deal.II_DIR`) points to your deal.II build directory.  
2) Link or create `snippet.cc` with either `scripts/work_on_test.sh` (existing test) or `scripts/copy_test.sh` (new variant).  
3) Run CMake/configure; it will validate the symlink, set include paths, and copy `.clang-format` if available.  
4) Build/run the test.  
5) Update outputs with `scripts/copy_output.sh` (single output) or `scripts/fix_golden_outputs.sh` (bulk from `LastTest.log`).  
6) Continue editing/rebuilding; `snippet.cc` remains the anchor for this repository.
