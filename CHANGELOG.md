# Changelog

All notable changes to this project are documented in this file.

The format is based on [keep a changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [semantic versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Breaking

* Tab completion changed to a new API that also supports input validation. All previous `shifu_cmd_cpt*` functions are now named `shifu_cmd_val*` ([#81])
* Removed `shifu_add_cpts`. Functions passed to `shifu_cmd_valf` must now print one allowed value to stdout per line ([#81])

### Added

* Input validation: `shifu_cmd_vale` and `shifu_cmd_valf` now reject invalid values before running a command, exiting `1` with an error on stderr. This covers single and repeatable option values, used `=ENV_VAR` values, and positional and remaining arguments. Defaults and bare `shifu_cmd_opto` flags are skipped ([#81])
* `shifu_cmd_vale` help output now includes an `Allowed:` line listing the valid values ([#81])
* Options may now appear after remaining arguments (`shifu_cmd_args`), continuing to parse until only remaining arguments or the end-of-options delimiter (`--`) are left ([#75])
* Repeatable required options: `shifu_cmd_optr` now supports `VAR...`, just like `shifu_cmd_optd`; each occurrence is collected into a list iterated with `shifu_itr_list`, at least one value is required, and combining `...` with `=ENV_VAR` is rejected ([#77])
* `--shifu-validate`: validates a CLI's configuration without running commands, checking `shifu_help_flags`, command definitions, options, positional and remaining arguments, completions, and referenced functions. It collects and prints all errors to stderr and exits `1`, or prints nothing and exits `0` when valid ([#80])

### Changed

* Option help output now lists `Env Var:` above `Default:` to match precedence order ([#81])
* `--shifu-validate` error messages now refer to value functions instead of completions ([#81])
* Option and help flags are now validated to start with `-` (not bare `-` or `--`) and contain only letters, digits, `.`, `_`, or `-` ([#76])
* Configuration checks that previously ran during normal CLI usage now only run with `--shifu-validate` ([#80])

## [0.2.2] - 2026-12-25

### Added

* `shifu_cmd_opto`: an optional-value option; the flag may be omitted, take a value, or appear bare. The `<bare_value>` argument sets the form: a literal (a bare flag sets the variable to the literal, a value attaches with `=`), `:greedy:` (a bare flag sets no value, `--flag value` and `--flag=value` both set one), or `:strict:` (a value attaches with `=` only, a bare flag sets no value) ([#61])
* `shifu_bare_opt`: returns 0 when an optional-value flag is passed bare, 1 otherwise ([#61])
* Non-leaf command help now includes a `Usage` line, e.g. `cmd [OPTIONS] SUBCOMMAND` ([#66])
* Environment variables: `shifu_cmd_optd`, `shifu_cmd_opto`, and `shifu_cmd_optr` can now read their value from one or more environment variables by listing `=ENV_VAR` with the flags before `--`. Precedence is `flag > environment variable > default`, the first set variable in declaration order is used (even if empty), and generated help lists the variable names on an `Env Var:` line ([#68])

### Fixed

* Improved error shown when a required option declared on a non-leaf command with `:eager:` is missing. The error is now reported at that command, whose help lists the option, instead of at the leaf command whose help does not; and it lists the option's flags and the command ([#65])
* Non-leaf command help no longer lists deferred options, which cannot be supplied at that command; they still appear in the help for leaf subcommands ([#66])
* Help for options with a default now omits `Default:` when the default is empty, `""` ([#69])

## [0.2.1] - 2026-08-16

### Added

* Bundled short options: a single dash followed by a bundle of short options is expanded, so `-abc` is equivalent to `-a -b -c`. A required option or one with a default may end a bundle and will consume the next argument (`-abo file`). Exact multi-character, single-dash flags such as `-readonly` still take precedence, and a help flag in any bundle position will short-circuit to showing the help ([#53])
* Attached short option values: an option's short flag accepts its value attached directly to it, so `-ofile` is equivalent to `-o file`, including at the tail of a bundle (`-abofile`). The `=` specifier now works on short flags (`-o=file`) and on repeatable flags (`-i=one`, `--list=one`) ([#54])

### Fixed

* Repeatable options, `VAR...`, declared with `:defer:` no longer error with "Invalid variable name"; they now accrue values like a repeatable option declared in a leaf command ([#56])
* Tab completion for option values now works when the value is specified with `=`, so `--opt=<TAB>` and `-o=<TAB>` complete the same values as with space-separated form, in both bash and zsh ([#57])
* Leaf commands without `shifu_cmd_args` now error on any extra arguments instead of silently forwarding them to the command function via `$@` ([#59])
* Under `set -u`, leaf commands declaring `shifu_cmd_args` without a preceding positional (`shifu_cmd_argr`) no longer exit with an "unbound variable" error ([#59])

## [0.2.0] - 2026-07-12

### Breaking

* Removed the `shifu_allow_options_anywhere` configuration variable. To pass an argument that starts with a dash, use the newly added end-of-options delimiter, `--` ([#49])

### Added

* Repeatable flags: suffix the variable name with `...` to make the flag repeatable, so each time it is used its argument is accrued instead of overwriting the previous value. A non-empty `<default>` becomes the first item in the list ([#45])
* `shifu_itr_list`: iterate over the arguments accrued by a repeatable flag in a `while` loop; the variable itself is not assigned the values ([#45])
* Equals as an option-value specifier: long flags now accept `--flag=value` in addition to a space between the flag and its value ([#39])
* End-of-options delimiter (`--`): a bare `--` stops option parsing, and every argument after it is treated as a non-option argument, even if it begins with `-`. These fill any positional arguments, then overflow into `$@`. Use it to pass a value that starts with a dash, or to forward flags to another command. Tab completion is supported after `--` ([#49])
* Options may now appear after positional arguments, with tab completion support ([#48])

## [0.1.0] - 2026-03-29

### Added

* Initial release: a declarative framework that makes creating powerful CLIs from shell scripts simple, all in a single POSIX shell file with no dependencies
* Commands as the core building block: a DSL of `cmd` functions that shifu uses to build a CLI, run or referenced as subcommands via `shifu_run`
* Command info is specified with functions: `shifu_cmd_name`, `shifu_cmd_subs`, `shifu_cmd_func`, `shifu_cmd_help`, and `shifu_cmd_long`
* Argument parsing: options `shifu_cmd_optb` (binary), `shifu_cmd_optd` (with default), and `shifu_cmd_optr` (required), plus positional and remaining arguments `shifu_cmd_argr` and `shifu_cmd_args`. Options declared in a parent command can be scoped across its subcommands via `:eager:` and `:defer:` modes
* Help string formatting: auto-generated, (sub)command scoped help
* Tab completion for interactive shells, including enumerated values (`shifu_cmd_cpte`), custom completion functions (`shifu_cmd_cptf` with `shifu_add_cpts`), and path completion (`shifu_cmd_cptp`)
* Configuration variables: `shifu_allow_options_anywhere`, `shifu_complete_single_dash_options`, and `shifu_help_flags`
* `shifu_less`: expose the `cmd` functions without the `shifu_` prefix
* Compatibility with POSIX-based shells; tested with ash, bash, dash, ksh, and zsh

[Unreleased]: https://github.com/Ultramann/shifu/compare/v0.2.2...HEAD
[0.2.2]: https://github.com/Ultramann/shifu/compare/v0.2.1...v0.2.2
[0.2.1]: https://github.com/Ultramann/shifu/compare/v0.2.0...v0.2.1
[0.2.0]: https://github.com/Ultramann/shifu/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/Ultramann/shifu/releases/tag/v0.1.0

[#81]: https://github.com/Ultramann/shifu/pull/81
[#80]: https://github.com/Ultramann/shifu/pull/80
[#77]: https://github.com/Ultramann/shifu/pull/77
[#76]: https://github.com/Ultramann/shifu/pull/76
[#75]: https://github.com/Ultramann/shifu/pull/75
[#69]: https://github.com/Ultramann/shifu/pull/69
[#68]: https://github.com/Ultramann/shifu/pull/68
[#66]: https://github.com/Ultramann/shifu/pull/66
[#65]: https://github.com/Ultramann/shifu/pull/65
[#61]: https://github.com/Ultramann/shifu/pull/61
[#59]: https://github.com/Ultramann/shifu/pull/59
[#57]: https://github.com/Ultramann/shifu/pull/57
[#56]: https://github.com/Ultramann/shifu/pull/56
[#54]: https://github.com/Ultramann/shifu/pull/54
[#53]: https://github.com/Ultramann/shifu/pull/53
[#49]: https://github.com/Ultramann/shifu/pull/49
[#48]: https://github.com/Ultramann/shifu/pull/48
[#45]: https://github.com/Ultramann/shifu/pull/45
[#39]: https://github.com/Ultramann/shifu/pull/39
