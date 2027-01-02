<p align="center">
  <img src="./assets/banner_dark.svg#gh-dark-mode-only" width="65%">
  <img src="./assets/banner_light.svg#gh-light-mode-only" width="65%">
</p>

**SH**ell **I**nterface **F**ramework **U**tility, shifu, is a declarative framework that makes creating powerful CLIs from shell scripts simple. Shifu provides:

* argument parsing
* subcommand dispatch
* input validation
* help string formatting
* tab completion for interactive shells
* compatibility with POSIX-based shells; tested with:
  * ash, bash, dash, ksh, zsh

all in a single POSIX shell file with no dependencies.

Shell scripts are great for gluing terminal programs together. But adding subcommands, scoped options, input validation, help strings, and tab completion means a lot of boilerplate that's hard to understand and maintain. Shifu offers an API to wire up your CLI succinctly, letting you focus on real functionality.

## Table of contents

* [Installation](#installation)
* [Quickstart](#quickstart)
* [Argument parsing](#argument-parsing)
* [Subcommand dispatching](#subcommand-dispatching)
* [Input values](#input-values)
  * [Input validation](#input-validation)
  * [Tab completion](#tab-completion)
* [FAQ](#faq)
* [API](#api)

## Installation

Since shifu is just a single POSIX-compatible script, all you need to do is get a copy of it and either put it in a location on your `PATH` or in the same directory as your CLI script.

```sh
curl -fsSLO https://github.com/Ultramann/shifu/releases/latest/download/shifu
```

## Quickstart

The core building block in shifu is a command. A command is a function, by convention ending in `_cmd`, that _only_ contains calls to shifu `cmd` functions. Together, these functions form a DSL that shifu uses to build your CLI. Commands are passed to shifu's command runner, `shifu_run`, or referenced as subcommands.

Commands are built from [command definition functions](#command-definition-functions):

| Function                            | Description                                 |
| ----------------------------------- | ------------------------------------------- |
| [`shifu_cmd_name`](#shifu_cmd_name) | Command name used on the command line       |
| [`shifu_cmd_func`](#shifu_cmd_func) | Target function to invoke when run          |
| [`shifu_cmd_help`](#shifu_cmd_help) | Brief help string shown in help             |
| [`shifu_cmd_long`](#shifu_cmd_long) | Long help string shown below the brief help |

Below is a very minimal, introductory shifu CLI script.

[`examples/intro`](/examples/intro)

```sh
#! /bin/sh

. "${0%/*}"/shifu || exit 1

intro_cmd() {
  shifu_cmd_name intro
  shifu_cmd_func intro_function
  shifu_cmd_help "An introduction shifu cli"
  shifu_cmd_long "This command function will invoke intro_function which prints
an option value provided by '-o' or '--option', defaults to none"
  shifu_cmd_optd -o --option -- OPTION none "Example option to echo"
}

intro_function() {
  echo "$OPTION"
}

shifu_run intro_cmd "$@"
```

Calling this CLI, we can see how `shifu_run` parses `-o shifu` into the variable `OPTION` and calls `intro_function`; and also automatically generates help strings.

```txt
$ examples/intro
none
$ examples/intro -o shifu
shifu
$ examples/intro --help
An introduction shifu cli

This command function will invoke intro_function which prints
an option value provided by '-o' or '--option', defaults to none

Options
  -o, --option [OPTION]
    Example option to echo
    Default: none
  -h, --help
    Show this help
```

The diagram below shows how shifu connects this CLI script to parse the command line arguments and print the value `shifu` in `intro_function`.

```
       examples/intro -o shifu ───────────────┐
                  ▲    ▲                      │
                  │    └────────────────┐     │
                  └──────────┐          │     │
    intro_cmd() {            │          │     │
      shifu_cmd_name intro ──┘          │     │
┌──── shifu_cmd_func intro_function     │     │
│     shifu_cmd_optd -o --option -- \ ──┘     │
│       OPTION none "Example option to echo"  │
│   }     ▲                                   │
│         └───────────────────────────────────┘
│
└─► intro_function() {
      echo "$OPTION"
    }
```

## Argument parsing

Shifu parses command line arguments into shell variables for the target function. Six argument types are supported, letting CLI authors accept expressive, flexible input from their users.

| Type                  | Function                            | Description                                                     |
| --------------------- | ----------------------------------- | --------------------------------------------------------------- |
| Binary flag           | [`shifu_cmd_optb`](#shifu_cmd_optb) | Sets to one value when the flag is present, another when absent |
| Option with default   | [`shifu_cmd_optd`](#shifu_cmd_optd) | Value set from the option using a default when omitted          |
| Optional-value option | [`shifu_cmd_opto`](#shifu_cmd_opto) | Flag may take a value or appear bare                            |
| Required option       | [`shifu_cmd_optr`](#shifu_cmd_optr) | Value set from the option that must be provided                 |
| Positional argument   | [`shifu_cmd_argr`](#shifu_cmd_argr) | Value set by position rather than an option                     |
| Remaining arguments   | [`shifu_cmd_args`](#shifu_cmd_args) | Any extra arguments, collected for the function                 |

Demonstrations of different argument parsing capabilities below all use the following command.

[`examples/parse`](/examples/parse)

```sh
#! /bin/sh

. "${0%/*}"/shifu || exit 1

parse_cmd() {
  shifu_cmd_name parse
  shifu_cmd_func parse_function
  shifu_cmd_help "An argument parsing shifu example"
  shifu_cmd_long "Reads SOURCE and writes to OUTPUT, demonstrating how shifu parses
option values, bundled short options, interspersed options and arguments, and the
end-of-options delimiter"

  shifu_cmd_optb -v --verbose -- VERBOSE false true  "Verbose output"
  shifu_cmd_optb -f --force   -- FORCE   false true  "Force overwrite"
  shifu_cmd_optd -o --output  -- OUTPUT  stdout      "Output destination"
  shifu_cmd_opto    --color   -- COLOR   auto always "When to colorize output"
  shifu_cmd_optr -n --name    -- NAME                "Run name"
  shifu_cmd_argr SOURCE "File to read"
  shifu_cmd_args "Extra files"
}

parse_function() {
  printf 'VERBOSE=%s, FORCE=%s, OUTPUT=%s, COLOR=%s, NAME=%s, SOURCE=%s, $@=(%s)\n' \
    "$VERBOSE" "$FORCE" "$OUTPUT" "$COLOR" "$NAME" "$SOURCE" "$*"
}

shifu_run parse_cmd "$@"
```

### Option values

An option that takes a value can read it from the next argument, attached to a short flag, or specified with an `=`.

```sh
parse -n report in.txt      # NAME=report, from the next argument
parse -nreport in.txt       # NAME=report, attached to the short flag
parse -n=report in.txt      # NAME=report, short flag with =
parse --name report in.txt  # NAME=report, long form
parse --name=report in.txt  # NAME=report, long form with =
```

These forms work for any option that takes a value. An optional-value option attaches its value with `=` (or a space in its `:greedy:` form); see [`shifu_cmd_opto`](#shifu_cmd_opto).

### Environment variables

Options declared with `shifu_cmd_optd`, `shifu_cmd_opto`, and `shifu_cmd_optr` can also be set from environment variables declared with `=ENV_VAR` alongside their flags. Precedence is `flag > environment variable > default`, and generated help lists them on an `Env Var:` line; see [Setting options from environment variables](#setting-options-from-environment-variables) for details and rules.

### Combining short options

Short options, those with a single dash and one character, can be passed together, in a bundle, behind one dash. Notes:

* A required/default option may end a bundle and the following argument will be parsed as the last option's value
* An option declared with more than one character after its dash is matched exactly and takes precedence over bundling, so a flag declared as `-readonly` is always read whole, never as `-r -e ...`
* A help flag triggers help from any position in a bundle, so both `-vh` and `-hv` print help and exit
  * This also works if a different help flag is specified with [`shifu_help_flags`](#shifu_help_flags)

```sh
parse -vf -n report in.txt  # VERBOSE=true, FORCE=true, NAME=report
parse -vfn report in.txt    # VERBOSE=true, FORCE=true, NAME=report
parse -vfnreport in.txt     # VERBOSE=true, FORCE=true, NAME=report
parse -vh in.txt            # prints help
```

### Interspersed options and arguments

Options may appear before or after positional and remaining arguments. Non-option arguments fill positionals in declaration order, then overflow into remaining arguments. Option parsing continues until `--` is encountered.

```sh
parse -n report in.txt -v
  # VERBOSE=true, FORCE=false, OUTPUT=stdout, COLOR=auto, NAME=report, SOURCE=in.txt, $@=()
parse in.txt -vf -n report
  # VERBOSE=true, FORCE=true, OUTPUT=stdout, COLOR=auto, NAME=report, SOURCE=in.txt, $@=()
parse -n report -v in.txt a.txt b.txt
  # VERBOSE=true, FORCE=false, OUTPUT=stdout, COLOR=auto, NAME=report, SOURCE=in.txt, $@=(a.txt b.txt)
parse -n report in.txt a.txt -v
  # VERBOSE=true, FORCE=false, OUTPUT=stdout, COLOR=auto, NAME=report, SOURCE=in.txt, $@=(a.txt)
```

### End-of-options delimiter

A bare `--` stops option parsing; every argument after it is treated as a non-option argument, even if it begins with `-`, filling positional arguments and then overflowing into `$@`. Use it to pass a value that starts with a dash, or to forward flags to another command. Note that this delimiter is what you type when running a shifu CLI; it is unrelated to the `--` separator in an option declaration (like the `shifu_cmd_optb` lines in the `parse` command above), which sits between the option's flags and its parsing configuration.

```sh
parse -n report -- -v in.txt
  # VERBOSE=false, FORCE=false, OUTPUT=stdout, COLOR=auto, NAME=report, SOURCE=-v, $@=(in.txt)
parse -n report -- -weird.txt
  # VERBOSE=false, FORCE=false, OUTPUT=stdout, COLOR=auto, NAME=report, SOURCE=-weird.txt, $@=()
parse -n report -- --output out.txt
  # VERBOSE=false, FORCE=false, OUTPUT=stdout, COLOR=auto, NAME=report, SOURCE=--output, $@=(out.txt)
parse -n report in.txt -- --flag
  # VERBOSE=false, FORCE=false, OUTPUT=stdout, COLOR=auto, NAME=report, SOURCE=in.txt, $@=(--flag)
```

## Subcommand dispatching

Shifu supports subcommands for grouping related functionality. Use [`shifu_cmd_subs`](#shifu_cmd_subs) instead of [`shifu_cmd_func`](#shifu_cmd_func) to reference subcommand, `_cmd`, functions by name. When called, [`shifu_run`](#shifu_run) recursively matches command line arguments against the names declared with [`shifu_cmd_name`](#shifu_cmd_name) in each subcommand. Once a command is found using `shifu_cmd_func`, `shifu_run` calls the function by name as shown in the quickstart.

Here's what the minimal structure of a subcommand CLI looks like, with help strings omitted to highlight the subcommand and function references.

```sh
root_cmd() {
  shifu_cmd_name root
  shifu_cmd_subs sub_cmd   # -┐
}                          #  │
                           #  │
sub_cmd() {  # <──────────────┘
  shifu_cmd_name sub
  shifu_cmd_func sub_func  # -┐
}                          #  │
                           #  │
sub_func() { # <──────────────┘
  echo "Hello from sub_func"
}

shifu_run root_cmd "$@"
```

If this script were saved and made executable in a file named `root` and called with `root sub`, `shifu_run` would match `sub` against the name declared in `sub_cmd` and dispatch to `sub_func`.

```txt
$ root sub
Hello from sub_func
```

Arguments and help strings are scoped to each subcommand. Parent commands can also declare shared options once instead of repeating them in each subcommand, and control when those options are parsed. See the [Option and argument functions notes](#notes) API section for details.

Below is a demo of [`examples/dispatch`](/examples/dispatch), a CLI with two subcommands, `hello` and `echo`, each with their own arguments. Annotated source code of the CLI can be found in the expandable section below the demo.

<p>
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="/assets/dispatch_demo_dark.gif">
  <img src="/assets/dispatch_demo_light.gif" alt="Dispatch">
</picture>
</p>

<details>

<summary><b>Source code and walkthrough</b></summary>
<sub><br></sub>

Note, this example calls `shifu_less` after sourcing `shifu` to provide a version of the `shifu_cmd` functions without the `shifu_` prefixes.

[`examples/dispatch`](/examples/dispatch)

```sh
#! /bin/sh

# Source, "import", shifu
. "${0%/*}"/shifu && shifu_less || exit 1

# Write root command
dispatch_cmd() {
  # Name the command
  cmd_name dispatch
  # Add subcommands
  cmd_subs hello_cmd echo_cmd
  # Add help for the command
  cmd_help "A dispatch shifu example"
  # Add long help for the command
  cmd_long "An example shifu cli demonstrating
  * subcommand dispatch
  * argument parsing
  * scoped help generation"
  # Add deferred binary option, inherited by subcommands
  cmd_optb :defer: -D --deferred -- DEFERRED false true "Deferred binary option"
}

# Write first subcommand, referenced in `cmd_subs` above
hello_cmd() {
  cmd_name hello
  # Add target function
  cmd_func dispatch_hello
  cmd_help "A hello world subcommand"
  cmd_long "A subcommand that prints greeting with arguments"
  # Add option, will populate variable `NAME` when parsing cli args
  # NAME defaults to 'mysterious user' if -n/--name aren't provided
  cmd_optd -n --name -- NAME "mysterious user" "Name to greet"
}

# Write first subcommand target function
dispatch_hello() {
  [ "$DEFERRED" = true ] && message="☝ " || message=""
  echo "${message}Hello, $NAME!"
}

# Write second subcommand, referenced in `cmd_subs` above
echo_cmd() {
  cmd_name echo
  cmd_func dispatch_echo
  cmd_help "An echo subcommand"
  cmd_long "A subcommand that prints results of parsed arguments"
  # Add options and positional argument
  cmd_optr -r --required -- REQUIRED   "Example required option w/ argument"
  cmd_optd -d --default  -- DEFAULT    "default" "Example option w/ argument"
  cmd_argr                  POSITIONAL "Example positional argument"
}

# Write second subcommand target function
dispatch_echo() {
  # Use variables populated by option/argument functions
  echo "Deferred binary option: $DEFERRED"
  echo "Required option:        $REQUIRED"
  echo "Option w/ default:      $DEFAULT"
  echo "Positional argument:    $POSITIONAL"
}

# Run root command passing all script arguments
shifu_run dispatch_cmd "$@"
```

The diagram below shows how shifu is connecting together this CLI script to print the value `☝ Hello, World!` in `dispatch_hello`.

```
┌───────────── sets to ─────────────┐
│ ┌──────────── true ──────────────┐│
│ │                                ▼│
│ │        examples/dispatch hello -D --name World ──────────────────────┐
│ │                     ▲      ▲         ▲                               │
│ │                     │      │         └─────────────────────────────┐ │
│ │                     │      └────────────────────────────────┐      │ │
│ │ dispatch_cmd() {    │              ┌──► hello_cmd() {       │      │ │
│ │   cmd_name dispatch ┘              │      cmd_name hello ───┘      │ │
│ │   cmd_subs hello_cmd echo_cmd ─────┘  ┌── cmd_func dispatch_hello  │ │
│ └── cmd_optb :defer: -D --deferred \ ┌──┘ cmd_optd -n --name \ ──────┘ │
└────►  -- DEFERRED false true \       │  ┌──►  -- NAME "mysterious \    │
        "Deferred binary option"       │  │     user" "Name to greet"    │
    }                                  │  │ }                            │
      ┌────────────────────────────────┘  └──────────────────────────────┘
      │
      └─► dispatch_hello() {
            [ "$DEFERRED" = true ] && message="☝ " || message=""
            echo "${message}Hello, $NAME!"
          }
```

</details>

## Input values

Shifu supports declaring the values accepted by options and arguments, powering two features from a single declaration:

* [Input validation](#input-validation): rejecting disallowed values before your command runs
* [Tab completion](#tab-completion): suggesting valid values interactively in bash and zsh

Accepted values can be declared with these [value functions](#value-functions). Depending on the type, shifu can validate the value, complete it, or both:

| Type     | Function                            | Description                                       | Validation | Completion |
| -------- | ----------------------------------- | ------------------------------------------------- | :--------: | :--------: |
| Enum     | [`shifu_cmd_vale`](#shifu_cmd_vale) | Static list of allowed values                     | ✓          | ✓          |
| Function | [`shifu_cmd_valf`](#shifu_cmd_valf) | Dynamic list printed one value per line to stdout | ✓          | ✓          |
| Path     | [`shifu_cmd_valp`](#shifu_cmd_valp) | Filesystem paths (files, directories, or globs)   |            | ✓          |

### Input validation

Using `shifu_cmd_vale` or `shifu_cmd_valf`, shifu rejects anything outside the allowed values before running your command function. Invalid values (including from environment variables) exit non-zero with a single error line to stderr, and enumerations are also listed under `Allowed:` in help strings.

Below is a demo of [`examples/validate`](/examples/validate) showing input validation capabilities. Source code and example usage can be found in the expandable section below the demo.

<p>
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="/assets/validate_demo_dark.gif">
  <img src="/assets/validate_demo_light.gif" alt="Input validation">
</picture>
</p>

<details>

<summary><b>Source code and example usage</b></summary>
<sub><br></sub>

[`examples/validate`](/examples/validate)

```sh
#! /bin/sh

. "${0%/*}"/shifu && shifu_less || exit 1

validate_cmd() {
  cmd_name validate
  cmd_func validate_function
  cmd_help "An input validation shifu example"
  cmd_long "Demonstrates runtime input validation for enum and function values"

  cmd_optd -e --enum =ENUM_ENV -- ENUM_VAL one "Enum validation"
  cmd_vale one two three
  cmd_optd -f --func -- FUNC_VAL "" "Function validation, available shells"
  cmd_valf available_shells
}

available_shells() {
  # dynamically list supported shells installed on this system
  for s in ash bash dash ksh zsh; do
    command -v "$s" >/dev/null 2>&1 && echo "$s"
  done
}

validate_function() {
  printf 'ENUM_VAL=%s, FUNC_VAL=%s\n' "$ENUM_VAL" "$FUNC_VAL"
}

shifu_run validate_cmd "$@"
```

```txt
$ examples/validate -e one -f bash
ENUM_VAL=one, FUNC_VAL=bash
$ ENUM_ENV=two examples/validate -f zsh
ENUM_VAL=two, FUNC_VAL=zsh
$ ENUM_ENV=bad-env examples/validate -e three -f dash
ENUM_VAL=three, FUNC_VAL=dash
$ examples/validate -e bad-enum
Invalid -e/--enum value: 'bad-enum' (allowed: one, two, three)
$ examples/validate -f bad-shell
Invalid -f/--func value: 'bad-shell' (allowed: bash, dash, ksh, zsh)
$ ENUM_ENV=bad-env examples/validate
Invalid -e/--enum value: 'bad-env' (allowed: one, two, three)
```

</details>

### Tab completion

Since shifu knows all about the structure of your CLI, it can generate tab completion code for interactive shells that support it, bash and zsh.

By default, subcommand and option names can be tab completed. The same `shifu_cmd_vale` and `shifu_cmd_valf` declarations used to validate inputs also power value completions automatically, and `shifu_cmd_valp` adds filesystem path completions.

Below is a demo of [`examples/tab`](/examples/tab) showing tab completion capabilities. Source code and instructions to run the example can be found in the expandable section below the demo.

<p>
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="/assets/tab_demo_dark.gif">
  <img src="/assets/tab_demo_light.gif" alt="Tab completion">
</picture>
</p>

<details>

<summary><b>Source code and running instructions</b></summary>
<sub><br></sub>

[`examples/tab`](/examples/tab)

```sh
#! /bin/sh

. "${0%/*}"/shifu && shifu_less || exit 1

tab_cmd() {
  cmd_name tab
  cmd_help "A tab completion shifu example"
  cmd_long "An example shifu cli demonstrating completions for
  * subcommand names
  * option names
  * option values with
    * enum completions
    * function completions
    * path completions"
  cmd_subs completion_cmd demo_cmd
}

completion_cmd() {
  cmd_name completion
  cmd_help "Main command with example options and tab completion capabilities"
  cmd_func no_op

  cmd_optd -e --enum -- ENUM_COMP enum_comp "Enum completion"
  cmd_vale magic value
  cmd_optd -f --func -- FUNC_COMP func_comp "Function completion, file extensions"
  cmd_valf file_ext_completions
  cmd_argr              PATH_COMP "Path completion"
  cmd_valp :files:
}

file_ext_completions() {
  # dynamically complete with extensions from files in current directory
  ls -1 | grep '\.' | sed 's/.*\.//' | sort -u
}

demo_cmd() {
  cmd_name demo
  cmd_help "No-op command to show multiple subcommand completion options"
  cmd_func no_op
}

no_op() { :; }

shifu_run tab_cmd "$@"
```

If you'd like to test the tab completion from this example you can easily do so from a bash or zsh (requires autoloading `compinit`) terminal by running

```sh
export PATH="$PATH:$(pwd)/examples"
```

so your shell can find the example `tab` CLI, and

```sh
eval "$(examples/tab --tab-completion bash)"
# or, choose for your shell
eval "$(examples/tab --tab-completion zsh)"
```

then tabbing along to the beat.

</details>

#### Enable

1. Ensure your CLI is in a directory on your shell's `PATH`
1. Ensure your CLI has access to shifu; either by putting shifu in the same `PATH` directory as your CLI or adding shifu to another `PATH` directory
1. If you're using zsh, ensure that you've loaded and run `compinit` before the following eval call in your zshrc file
1. Add the following line to your shell's rc file, replacing `<your-cli>` with the name of your CLI and `<shell>` with a supported shell: bash or zsh
   ```sh
   eval "$(<your-cli> --tab-completion <shell>)"
   ```

These instructions can also be found by running
```sh
<your-cli> --tab-completion help
```

## FAQ

* Why? This isn't what shell scripts are for.
  * Fair. However, sometimes a shell is all you want to require your users to have while still enabling a sophisticated CLI UX; shifu can help deal with the CLI boilerplate in those situations and let you focus on real functionality
  * Plus. Consider the following quote

    > If you only do what you can do, then you will never be better than what you are.
    >
    > \- Master Shifu, Kung Fu Panda
    
    Shifu gives CLI shell scripts the opportunity to be better than they are
  * Finally. I want to use something like shifu, maybe others do too

* What else is out there?
  So you vibe with the problem that shifu is solving but not with its implementation or limitations and want to know what alternatives are available. No worries, there are some great projects in this space that approach it very differently.

  * [argc](https://github.com/sigoden/argc): parses CLI specification from comments in script
  * [bashly](https://github.com/DannyBen/bashly): generates bash script from a YAML configuration
  * [getoptions](https://github.com/ko1nksm/getoptions): sophisticated POSIX shell option parser

  <br>

  |                                | argc     | bashly   | getoptions | shifu  |
  |--------------------------------|:--------:|:--------:|:----------:|:------:|
  | **Features**                   |          |          |            |        |
  | Argument parsing               | ✓        | ✓        | ✓          | ✓      |
  | Subcommand dispatch            | ✓        | ✓        |            | ✓      |
  | Input validation               | ✓        | ✓        | ✓          | ✓      |
  | Tab completion                 | ✓        | ✓        |            | ✓      |
  | Help generation                | ✓        | ✓        | ✓          | ✓      |
  | Man page generation            | ✓        | ✓        |            |        |
  | **Approach**                   |          |          |            |        |
  | Implementation                 | rust     | ruby     | shell      | shell  |
  | Framework form                 | binary   | gem      | script     | script |
  | Target shell                   | bash     | bash     | POSIX      | POSIX  |
  | Framework required at runtime  | optional | no       | optional   | yes    |

* How does shifu name its variables/functions, will they collide with those in my script?
  * Shifu takes special care to prefix all variables/functions with `shifu` or `_shifu`
  * Calling `shifu_less` after sourcing shifu will create versions of all the `cmd` functions without the `shifu` prefix. This makes command code less busy, but adds function names that are more likely to cause a collision with those in your script

* What's with the `. "${0%/*}"/shifu || exit 1`?
  * `.` is the POSIX source command; it executes a file in the current shell, making shifu's functions available to your script, akin to importing
  * `"${0%/*}"` is parameter expansion that strips the filename from `$0` (the script path), leaving just the directory. This lets your script find shifu relative to itself rather than relying on `PATH`
  * `|| exit 1` exits the script if sourcing fails (e.g., shifu not found), preventing cryptic errors later
  * If shifu is on your `PATH`, you can simply use `. shifu || exit 1`

## API

* [Command runner](#command-runner)
* [Command definition functions](#command-definition-functions)
* [Option and argument functions](#option-and-argument-functions)
* [Value functions](#value-functions)
* [Configuration](#configuration)
* [Miscellaneous](#miscellaneous)
* [CLI validation](#cli-validation)

### Command runner

#### `shifu_run`
* Called at the end of a CLI script
* Takes the name of a command function, those ones that end in `_cmd` by convention, and all script arguments, `"$@"`
* Dispatches call by parsing arguments in `"$@"` based on information in command function
* Parses arguments that match subcommand names until the subcommand specifies a function to call with `shifu_cmd_func`
* Parses all unparsed arguments into variables declared in option and argument function calls
* Calls the function in `shifu_cmd_func` passing any still unparsed arguments
* Example
  ```sh
  shifu_run root_cmd "$@"
  ```

### Command definition functions

#### `shifu_cmd_name`
* Name used to reference command from command line arguments
* When the command is passed to `shifu_run` this name must match the name of the program for tab completion to work
* When the command is a subcommand the name is used to parse command line arguments
* Example
  ```sh
  shifu_cmd_name shifu
  ```

#### `shifu_cmd_subs`
* Subcommand function names to which the current command can route
* Example
  ```sh
  shifu_cmd_subs subcommand_one_cmd subcommand_two_cmd
  ```

#### `shifu_cmd_func`
* Name of function to run when command is invoked
* The function will be passed all command line arguments that weren't parsed while identifying the command
* Example
  ```sh
  shifu_cmd_func function_to_run
  ```

#### `shifu_cmd_help`
* Brief help string for the command
* Added in help above the help for command arguments
* Added to help when listing a command's subcommands
* Example
  ```sh
  shifu_cmd_help "Terse string to help users"
  ```

#### `shifu_cmd_long`
* Long help string for the command
* Added in help after brief help string
* Example
  ```sh
  shifu_cmd_long "Verbose string to really help users"
  ```

### Option and argument functions

There are six option and argument declaration functions:

| Type     | Function         | Parses                       |
|----------|------------------|------------------------------|
| Option   | `shifu_cmd_optb` | Binary option                |
| Option   | `shifu_cmd_optd` | Option with default          |
| Option   | `shifu_cmd_opto` | Optional-value option        |
| Option   | `shifu_cmd_optr` | Required option              |
| Argument | `shifu_cmd_argr` | Required positional argument |
| Argument | `shifu_cmd_args` | Remaining arguments          |

Option functions (`shifu_cmd_optb`, `shifu_cmd_optd`, `shifu_cmd_opto`, `shifu_cmd_optr`) parse flagged arguments into variables. They take one or more flags (e.g. `-v`, `--verbose`) and, for single-value options, `=ENV_VAR` [environment variables](#setting-options-from-environment-variables) before a required `--` separator, followed by parsing configuration. Flags must start with `-` (not bare `-` or `--`) and contain only letters, digits, `.`, `_`, or `-`. Argument functions (`shifu_cmd_argr`, `shifu_cmd_args`) parse positional arguments by order of declaration.

All option and argument functions accept a `variable` argument, the shell variable name that will be set when parsing, and a `help` string used in generated help output.

#### `shifu_cmd_optb`
* Binary option
* Variable is assigned a value depending on whether or not the option flag is set
* Takes no user value, so it does not use [`shifu_cmd_val*`](#value-functions)
* Signature
  ```sh
  shifu_cmd_optb <flags> -- <variable> <default> <set_value> <help>
  ```
* Example
  ```sh
  shifu_cmd_optb -v --verbose -- VERBOSE false true "Verbose output"
  ```
  ```sh
  cli             # VERBOSE=false
  cli --verbose   # VERBOSE=true
  ```

#### `shifu_cmd_optd`
* Option with default
* Variable has a default value which can be overwritten with the option flag and a following argument
* Signature
  ```sh
  shifu_cmd_optd <flags> -- <variable> <default> <help>
  ```
* Example
  ```sh
  shifu_cmd_optd -o --output -- OUTPUT "out" "Output file"
  ```
  ```sh
  cli                   # OUTPUT=out
  cli --output result   # OUTPUT=result
  ```
* Suffix the variable name with `...` to make the flag repeatable; see [Repeatable options](#repeatable-options)

#### `shifu_cmd_opto`
* Optional-value option
* The flag may be absent, take a value, or appear bare (provided, but with no value)
* Signature
  ```sh
  shifu_cmd_opto <flags> -- <variable> <default> <bare_value> <help>
  ```
* The `<bare_value>` argument sets how the flag takes its value and what a bare flag does; it can be a literal, `:greedy:`, or `:strict:`
  * A literal (e.g. `always`)
    * A value attaches with `=` only
    * A bare flag sets `<variable>` to the literal
    ```sh
    shifu_cmd_opto --color -- COLOR auto always "When to colorize output"
    ```
    ```sh
    cli               # COLOR=auto
    cli --color=none  # COLOR=none
    cli --color none  # COLOR=always, "none" not consumed as the value
    cli --color       # COLOR=always
    ```
  * `:greedy:`
    * Greedily consumes the next argument as the value
    * A value can also attach with `=`
      * A value beginning with `-` is never consumed as the next argument; use this form instead
    * A bare flag sets no value, detect it with `shifu_bare_opt`
    ```sh
    shifu_cmd_opto --color -- COLOR auto :greedy: "When to colorize output"
    ```
    ```sh
    cli               # COLOR=auto
    cli --color=none  # COLOR=none
    cli --color none  # COLOR=none
    cli --color       # shifu_bare_opt COLOR is true
    ```
  * `:strict:`
    * Strictly never consumes the next argument
    * A value attaches with `=` only
    * A bare flag sets no value, detect it with `shifu_bare_opt`
    ```sh
    shifu_cmd_opto --color -- COLOR auto :strict: "When to colorize output"
    ```
    ```sh
    cli               # COLOR=auto
    cli --color=none  # COLOR=none
    cli --color none  # shifu_bare_opt COLOR is true, "none" not consumed as the value
    cli --color       # shifu_bare_opt COLOR is true
    ```
* Detect a bare flag in the leaf function with [`shifu_bare_opt`](#shifu_bare_opt)

#### `shifu_cmd_optr`
* Required option
* Variable must be set with the option flag and a following argument, error if not provided
* Signature
  ```sh
  shifu_cmd_optr <flags> -- <variable> <help>
  ```
* Example
  ```sh
  shifu_cmd_optr -e --env -- ENV "Operating environment"
  ```
  ```sh
  cli             # error: missing required option
  cli --env dev   # ENV=dev
  ```
* Suffix the variable name with `...` to make the flag repeatable, requiring at least one value; see [Repeatable options](#repeatable-options)

#### `shifu_cmd_argr`
* Required positional argument
* Variable is set from the next unparsed argument
* Signature
  ```sh
  shifu_cmd_argr <variable> <help>
  ```
* Example
  ```sh
  shifu_cmd_argr TARGET "Target to process"
  ```
  ```sh
  cli              # error: missing required argument
  cli myfile.txt   # TARGET=myfile.txt
  ```

#### `shifu_cmd_args`
* Remaining arguments
* Zero or more unparsed arguments passed to the target function (specified by `shifu_cmd_func`) via `$@`
* Signature
  ```sh
  shifu_cmd_args <help>
  ```
* Example
  ```sh
  shifu_cmd_args "Additional arguments"
  ```
  ```sh
  cli                 # $@ is empty
  cli one two three   # $@=(one two three)
  ```

#### Notes

##### Shared options in parent commands

The signatures and examples above are for leaf commands (those using `shifu_cmd_func`). When you have options that are shared across subcommands, like a `--verbose` flag, you can declare them once in a parent command (those using `shifu_cmd_subs`) instead of repeating them in every subcommand.

Option functions called in a parent command require a mode as the first argument. The mode changes when the option will be parsed, aka when it will be provided by the CLI user. The two available modes are:
* `:defer:` - option parsing is deferred until the leaf command, so the option can be provided alongside subcommand options
  ```sh
  shifu_cmd_optb :defer: -v --verbose -- VERBOSE false true "Verbose output"
  ```
  ```sh
  cli sub --verbose
  ```
* `:eager:` - option parsing happens before subcommand dispatch, so the option must be provided before the subcommand name
  ```sh
  shifu_cmd_optd :eager: -c --config -- CONFIG "default" "Config file"
  ```
  ```sh
  cli --config myconfig sub
  ```

##### Repeatable options

Options declared with `shifu_cmd_optd` and `shifu_cmd_optr` can be made repeatable by suffixing the variable name with `...`. Each time the flag is used, its value is collected into a list instead of overwriting the previous value. Iterate the collected values with [`shifu_itr_list`](#shifu_itr_list); the variable itself is not assigned the values.

* Repeatable flags cannot be combined with `=ENV_VAR` environment variables
* `shifu_cmd_optd`: a non-empty `<default>` becomes the first item in the list (only one default item is supported)
* `shifu_cmd_optr`: the flag must be provided at least once or shifu errors

```sh
shifu_cmd_optd --def -- DEFAULT...  "" "Optional list of values"
shifu_cmd_optr --req -- REQUIRED...    "Required list of values"
```
```sh
cli --def a --def b --req x  # DEFAULT has values: a, b; REQUIRED has values: x
cli --req x --req y          # DEFAULT has no values;    REQUIRED has values: x, y
cli --def a                  # error: missing required option (--req)
```

##### Setting options from environment variables

Options declared with `shifu_cmd_optd`, `shifu_cmd_opto`, and `shifu_cmd_optr` can be set from one or more environment variables by listing `=ENV_VAR` with the flags before the `--` separator. Precedence is `flag > environment variable > default`.

```sh
shifu_cmd_optd -o --output =OUTPUT -- OUTPUT out.txt "Output file"
```

```sh
cli                                  # OUTPUT=out.txt
OUTPUT=log.txt cli                   # OUTPUT=log.txt
OUTPUT=log.txt cli --output out.log  # OUTPUT=out.log
```

Rules:
1. Multiple `=ENV_VAR` tokens can be listed (e.g. `=ENV_VAR =ENV`); they are checked in declaration order and the first set variable is used, even if it is empty (`""`)
1. Generated help lists the environment variable names in declaration order on an `Env Var:` line
1. Required options (`shifu_cmd_optr`) have no default and still error if neither the flag nor an environment variable is set
1. Not supported on repeatable options (`...`), `shifu_cmd_optb`, `shifu_cmd_argr`, or `shifu_cmd_args`

##### Positional and remaining argument declaration rules

Positional and remaining argument functions (`shifu_cmd_argr`, `shifu_cmd_args`) can only be used in leaf commands. A leaf command that does not declare `shifu_cmd_args` rejects extra arguments with an error.

The option and argument declaration order in a command function matters:
1. Help is generated in declaration order
1. Help strings from parent commands' deferred options are similarly deferred to the end of the generated help string
1. Positional arguments are parsed in declaration order
1. Options must be declared before any positional arguments, and positional arguments before remaining arguments

### Value functions

Declare immediately after a value-taking option or argument (`shifu_cmd_optd`, `shifu_cmd_opto`, `shifu_cmd_optr`, `shifu_cmd_argr`, or `shifu_cmd_args`). Not applicable to `shifu_cmd_optb`, which takes no value.

#### `shifu_cmd_vale`
* Enumeration values
* Static list of allowed values for the preceding option or argument
* Adds `Allowed:` to help string
* Input validation: yes
* Tab completion: yes
* Signature
  ```sh
  shifu_cmd_vale <value>...
  ```
* Example
  ```sh
  shifu_cmd_vale debug info warn error
  ```

#### `shifu_cmd_valf`
* Function values
* Function taking no arguments that prints allowed values to stdout, one per line (empty lines are ignored)
* Executed in a subshell:
  * Cached per run
  * Never executed during `--help`
* Input validation: yes
* Tab completion: yes
* Signature
  ```sh
  shifu_cmd_valf <function>
  ```
* Example
  ```sh
  shifu_cmd_valf file_ext_completions

  file_ext_completions() {
    ls -1 | sed 's/.*\.//' | sort -u
  }
  ```

#### `shifu_cmd_valp`
* Path values
* Filesystem path completions for the preceding option or argument
* Takes a required mode argument:
  * `:files:` - complete files and directories
  * `:dirs:` - complete directories only. Note: in zsh, after navigating into a directory with no subdirectories, the completion system falls back to showing files. This is standard zsh behavior and differs from bash, which strictly shows only directories.
  * `:glob: "pattern"` - complete files matching a glob pattern
* Input validation: no (does not validate existence at runtime)
* Tab completion: yes
* Signature
  ```sh
  shifu_cmd_valp <mode> [<pattern>]
  ```
* Example
  ```sh
  shifu_cmd_valp :files:
  shifu_cmd_valp :dirs:
  shifu_cmd_valp :glob: "*.txt"
  ```

#### Notes
* Validation applies to:
  * Explicit CLI values
  * Used `=ENV_VAR` values (not overridden by a CLI flag)
  * Each item of a repeatable option (`...`)
  * Positional and remaining arguments
* Defaults on `shifu_cmd_optd`/`shifu_cmd_opto` and bare `shifu_cmd_opto` values are skipped at runtime

### Configuration

Shifu has a few variables that can be set after sourcing to change default behavior. Typically they are set just before calling `shifu_run`.

#### `shifu_complete_single_dash_options`
* Controls tab completion behavior when current word is a single `-`
* Type: bool
  * `false`, completing `-` only shows long options (`--option-name`)
  * `true`, completing `-` shows both short (`-o`) and long (`--option-name`) options
* Default: `false`
* Example
  ```sh
  shifu_complete_single_dash_options=true
  ```

#### `shifu_help_flags`
* Space-separated list of flags that trigger help output, override to change which flags show help. Follows the same flag rules as option functions (starts with `-`, not bare `-` or `--`, only letters, digits, `.`, `_`, or `-`)
* Type: string
* Default: `"-h --help"`
* Example
  ```sh
  shifu_help_flags="--help"
  ```

### Miscellaneous

#### `shifu_itr_list`
* Enables iteration over values collected by a repeatable flag (see [`shifu_cmd_optd`](#shifu_cmd_optd) and [`shifu_cmd_optr`](#shifu_cmd_optr))
* Use in `while` loop, passing variable name (without `...`). Each time through the loop, the variable is set to the next collected value
* Example
  ```sh
  shifu_cmd_optd -i --item -- ITEM... "" "List of items"

  process_func() {
    while shifu_itr_list ITEM; do
      echo "$ITEM"
    done
  }
  ```

#### `shifu_bare_opt`
* Returns 0 when the given variable's [`shifu_cmd_opto`](#shifu_cmd_opto) flag is bare (passed alone with no value), 1 otherwise
  * Holds even for a literal `<bare_value>`, so a bare flag stays distinguishable from the same value passed explicitly
* Call in the leaf function to detect a bare flag
* Example
  ```sh
  shifu_cmd_opto --color -- COLOR auto :greedy: "When to colorize output"

  run_func() {
    if shifu_bare_opt COLOR; then
      list_modes
      exit 1
    fi
  }
  ```

#### `shifu_less`
* Creates shorthand aliases for all `shifu_cmd_*` functions without the `shifu_` prefix (aka `cmd_name` instead of `shifu_cmd_name`)
* Called after sourcing shifu, typically on the same line
* Makes command definitions less verbose, but the shorter names are more likely to collide with functions in your script
* Example
  ```sh
  . "${0%/*}"/shifu && shifu_less || exit 1

  cli_cmd() {
    cmd_name cli
    cmd_optd -o -- OPTION default "An option"
    cmd_func cli_func
  }
  ```

### CLI validation

Shifu can validate if your CLI is configured correctly according to its rules without running it on every possible combination of inputs. These checks do not run during normal CLI usage, so running validation helps ensure end users will not encounter cryptic or confusing error messages due to a shifu misconfiguration.

```sh
<your-cli> --shifu-validate
```

If the configuration is valid, it prints nothing and exits `0`. If any check fails, it collects and prints all errors to stderr and exits `1`:

```txt
Validation errors (2):
* deploy_cmd: missing shifu_cmd_name
* status_cmd: option flags must start with - or --, got 'verbose'
```

Validation checks:

* Command definition functions: `shifu_cmd_name`, `shifu_cmd_subs`, `shifu_cmd_func`
  * Root command, `shifu_cmd_subs`, and `shifu_cmd_func` must be defined functions
  * `shifu_cmd_name` must be set and contain no spaces
  * Set exactly one of `shifu_cmd_subs` or `shifu_cmd_func`
  * No duplicate `shifu_cmd_name` values for the same parent command
* Options: `shifu_cmd_opt*`
  * Parent commands must specify `:eager:` or `:defer:`
  * At least one flag is required; flags must start with `-` (not bare `-` or `--`) and contain only letters, digits, `.`, `_`, or `-`
  * `=ENV_VAR` and option variable names must be valid shell identifiers
  * Declare options before positional or remaining arguments
  * Repeatable (`...`) options cannot be combined with `=ENV_VAR`
* Positional and remaining arguments: `shifu_cmd_argr`, `shifu_cmd_args`
  * Only allowed in leaf commands
  * `shifu_cmd_argr` variable names must be valid shell identifiers
  * No arguments after `shifu_cmd_args`
  * `shifu_cmd_args` can only be declared once
* Value functions: `shifu_cmd_val*`
  * Only one value function per option or argument
  * `shifu_cmd_valf` must be a defined function
* Help flags: `shifu_help_flags`
  * Follow the same rules as option flags
