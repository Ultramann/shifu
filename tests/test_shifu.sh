set -u
SHIFU_DEBUG_CASE=1

. ./shifu

# to see more color options run:
#   for c in {0..15}; do tput setaf $c; tput setaf $c | echo $c: text; done
shifu_red="$(tput setaf 1 2>/dev/null || true)"
shifu_green="$(tput setaf 2 2>/dev/null || true)"
shifu_grey="$(tput setaf "${SHIFU_TEST_GREY:-0}" 2>/dev/null || true)"
shifu_reset="$(tput sgr0 2>/dev/null || true)"

shifu_test_root_cmd() {
  shifu_cmd_name root
  shifu_cmd_help "Test root cmd help"
  shifu_cmd_subs shifu_test_sub_one_cmd shifu_test_sub_two_cmd

  shifu_cmd_optb :defer: -g --defer-bin -- DEFER_BIN false true "A test deferred binary arg"
  shifu_cmd_optd :defer: -G --defer-def =DEFER_DEF_ENV -- DEFER_DEF defer_def "A test deferred default arg"
  shifu_cmd_vale defer_one defer_two defer_three
}

shifu_test_sub_one_cmd() {
  shifu_cmd_name sub-one
  shifu_cmd_help "Test sub one cmd help"
  shifu_cmd_subs shifu_test_leaf_one_cmd shifu_test_leaf_two_cmd

  shifu_cmd_optd :defer: -S --sub-defer =SUB_DEFER_ENV -- SUB_DEFER sub_defer "A test sub-one deferred arg"
  shifu_cmd_valf make_fake_sub_defer_threeompletions
}

shifu_test_sub_two_cmd() {
  shifu_cmd_name sub-two
  shifu_cmd_help "Test sub two cmd help"
  shifu_cmd_subs shifu_test_leaf_three_cmd shifu_test_leaf_four_cmd

  shifu_cmd_optd :eager: -e --eager-test =EAGER_TEST_ENV -- EAGER_TEST eager-test "A test eager arg"
  shifu_cmd_vale eager option test
}

shifu_test_leaf_one_cmd() {
  shifu_cmd_name leaf-one
  shifu_cmd_help "Test leaf one cmd help"
  shifu_cmd_func shifu_test_leaf_func_one
  shifu_cmd_args "remaining argument help"
}

shifu_test_leaf_two_cmd() {
  shifu_cmd_name leaf-two
  shifu_cmd_help "Test leaf two cmd help"
  shifu_cmd_func shifu_test_leaf_func_two
}

shifu_test_leaf_three_cmd() {
  shifu_cmd_name leaf-three
  shifu_cmd_help "Test leaf three cmd help"
  shifu_cmd_func shifu_test_leaf_three_func
  shifu_cmd_args "remaining argument help"
}

shifu_test_leaf_four_cmd() {
  shifu_cmd_name leaf-four
  shifu_cmd_help "Test leaf four cmd help"
  shifu_cmd_func shifu_test_leaf_func_four

  shifu_cmd_optd -f --fake-arg -- FAKE_ARG fake_default "fake argument help"
  shifu_cmd_optd -t --test-arg -- TEST_ARG test_default "test argument help"
  shifu_cmd_argr POSITIONAL_ARG "positional argument help"
  shifu_cmd_args "remaining argument help"
}

shifu_test_leaf_func_one() {
  echo test_leaf_func_one $# "$@"
}

shifu_test_leaf_func_two() {
  leaf_two_args=$(shifu_test_format_args "$@")
}

shifu_test_leaf_three_func() {
  leaf_three_args=$(shifu_test_format_args "$@")
}

shifu_test_leaf_func_four() {
  leaf_four_args=$(shifu_test_format_args "$@")
}

shifu_test_all_options_cmd() {
  shifu_cmd_name all
  shifu_cmd_help "Test cmd all help"
  shifu_cmd_long "These are all the fancy things you can do with the all command"
  shifu_cmd_func no_op

  shifu_cmd_optb -f -- FLAG_BIN 0 1      "binary flag help"
  shifu_cmd_optr -a -- FLAG_REQ          "required flag help"
  shifu_cmd_optd -d -- FLAG_DEF def_flag "default argument flag help"
  shifu_cmd_optb --option-bin  -- OPTION_BIN 0 1                 "binary option help"
  shifu_cmd_optr --option-req  -- OPTION_REQ                     "required option help"
  shifu_cmd_optd --option-def  -- OPTION_DEF def_opt             "default argument option help"
  shifu_cmd_opto --option-opto -- OPTION_OPTO def_opto bare_opto "optional value option help"
  shifu_cmd_optb -F --flag-option-bin -- FLAG_OPTION_BIN 0 1 "binary flag/option help"
  shifu_cmd_optr -A --flag-option-req -- FLAG_OPTION_REQ     "required flag/option help"
  shifu_cmd_vale flag option arg
  shifu_cmd_optd -D --flag-option-def -- FLAG_OPTION_DEF def_flag_opt \
                                    "default argument flag/option help"
  shifu_cmd_valf make_fake_option_completions
  shifu_cmd_argr POSITIONAL_ARG_1 "positional argument one help"
  shifu_cmd_vale positional arg one
  shifu_cmd_argr POSITIONAL_ARG_2 "positional argument two help"
  shifu_cmd_valf make_fake_positional_completions
  shifu_cmd_args "remaining arguments help"
  shifu_cmd_valf make_fake_remaining_completions
}

no_op_cmd() {
  shifu_cmd_name no-op
  shifu_cmd_func no_op
}

no_op() { :; }

make_fake_option_completions() {
  printf '%s\n' flag option default
}

make_fake_positional_completions() {
  printf '%s\n' positional arg two
}

make_fake_remaining_completions() {
  printf '%s\n' remaining args
}

make_fake_sub_defer_threeompletions() {
  printf '%s\n' sub_defer_one sub_defer_two sub_defer_three
}

test_shifu_run_zero_args() {
  expected="shifu_run requires at least one argument, got 0"
  actual=$(shifu_run 2>&1)
  shifu_assert_non_zero exit_code $?
  shifu_assert_strings_equal output "$expected" "$actual"
}

test_shifu_run_one_arg() {
  expected="test_leaf_func_one 0"
  actual=$(shifu_run shifu_test_leaf_one_cmd 2>&1)
  shifu_assert_zero exit_code $?
  shifu_assert_strings_equal output "$expected" "$actual"
}

test_shifu_run_good() {
  expected="test_leaf_func_one 2 one two"
  actual=$(shifu_run shifu_test_root_cmd sub-one leaf-one one two 2>&1)
  shifu_assert_zero exit_code $?
  shifu_assert_strings_equal output "$expected" "$actual"
}

test_shifu_run_good_cmd_defer_arg() {
  shifu_run shifu_test_root_cmd sub-two leaf-three -g -G defer_one one two
  shifu_assert_zero exit_code $?
  shifu_assert_equal defer_bin "$DEFER_BIN" true
  shifu_assert_equal defer_def "$DEFER_DEF" defer_one
  shifu_assert_equal leaf_three_args "$leaf_three_args" "[one] [two]"
}

test_shifu_run_good_cmd_defer_and_eager_arg() {
  shifu_run shifu_test_root_cmd sub-two -e eager leaf-three -g -G defer_one one two
  shifu_assert_zero exit_code $?
  shifu_assert_equal eager_test "$EAGER_TEST" "eager"
  shifu_assert_equal defer_bin "$DEFER_BIN" true
  shifu_assert_equal defer_def "$DEFER_DEF" defer_one
  shifu_assert_equal leaf_three_args "$leaf_three_args" "[one] [two]"
}

test_shifu_run_args_all_set() {
  shifu_run shifu_test_all_options_cmd \
    -f \
    -a req_flag_value \
    -d not_default_flag_value \
    --option-bin \
    --option-req req_option_value \
    --option-def not_default_option_value \
    --flag-option-bin \
    --flag-option-req flag \
    -D option \
    positional arg \
    remaining args
  shifu_assert_zero exit_code $?
  # this acts as a proxy test for shifu_align_args, since we don't have $@ here
  shifu_assert_equal args_parsed $_shifu_args_parsed 17
  shifu_assert_equal flag_bin "$FLAG_BIN" 1
  shifu_assert_equal flag_req "$FLAG_REQ" "req_flag_value"
  shifu_assert_equal flag_def "$FLAG_DEF" "not_default_flag_value"
  shifu_assert_equal option_bin "$OPTION_BIN" 1
  shifu_assert_equal option_req "$OPTION_REQ" "req_option_value"
  shifu_assert_equal option_def "$OPTION_DEF" "not_default_option_value"
  shifu_assert_equal flag_option_bin "$FLAG_OPTION_BIN" 1
  shifu_assert_equal flag_option_req "$FLAG_OPTION_REQ" "flag"
  shifu_assert_equal flag_option_def "$FLAG_OPTION_DEF" "option"
  shifu_assert_equal positional_arg "$POSITIONAL_ARG_1" "positional"
  shifu_assert_equal positional_arg "$POSITIONAL_ARG_2" "arg"
}

test_shifu_run_args_not_required_unset() {
  shifu_run shifu_test_all_options_cmd \
    -a req_flag_value \
    --option-req req_option_value \
    --flag-option-req flag \
    positional arg
  shifu_assert_zero exit_code $?
  shifu_assert_equal args_parsed "$_shifu_args_parsed" 8
  shifu_assert_equal flag_bin "$FLAG_BIN" 0
  shifu_assert_equal flag_req "$FLAG_REQ" "req_flag_value"
  shifu_assert_equal flag_def "$FLAG_DEF" "def_flag"
  shifu_assert_equal option_bin "$OPTION_BIN" 0
  shifu_assert_equal option_req "$OPTION_REQ" "req_option_value"
  shifu_assert_equal option_def "$OPTION_DEF" "def_opt"
  shifu_assert_equal flag_option_bin "$FLAG_OPTION_BIN" 0
  shifu_assert_equal flag_option_req "$FLAG_OPTION_REQ" "flag"
  shifu_assert_equal flag_option_def "$FLAG_OPTION_DEF" "def_flag_opt"
  shifu_assert_equal positional_arg_1 "$POSITIONAL_ARG_1" "positional"
  shifu_assert_equal positional_arg_2 "$POSITIONAL_ARG_2" "arg"
  shifu_assert_equal array_length $# 0
}

test_shifu_run_required_args_unset() {
  run_test() {
    shifu_test_params @cmd_args expected_error -- "$@"
    actual=$(shifu_run shifu_test_all_options_cmd $cmd_args)
    shifu_assert_non_zero exit_code $?
    shifu_assert_string_contains error_message "$actual" "$expected_error"
  }
  shifu_parameterize_test run_test \
  -- flag         ""  "Required option, -a, is not set for the all command" \
  -- option       "-a flag_value"  "Required option, --option-req, is not set for the all command" \
  -- flag_option  "-a flag_value --option-req option_value" \
                    "Required option, -A/--flag-option-req, is not set for the all command" \
  -- positional   "-a flag_value --option-req option_value --flag-option-req flag" \
                    "Missing positional argument POSITIONAL_ARG_1"
}

shifu_test_options_after_positionals_cmd() {
  shifu_cmd_name options-after-positionals
  shifu_cmd_func shifu_test_options_after_positionals_func
  shifu_cmd_optd --opt -- VAR none "value option"
  shifu_cmd_optd -l --list -- LIST... "" "repeatable option"
  shifu_cmd_argr ARG_ONE "first positional"
  shifu_cmd_argr ARG_TWO "second positional"
  shifu_cmd_args "remaining arguments"
}

shifu_test_options_after_positionals_func() {
  printf 'option=%s one=%s two=%s repeated=' "$VAR" "$ARG_ONE" "$ARG_TWO"
  while shifu_itr_list LIST; do
      printf '[%s]' "$LIST";
  done
  printf ' remaining=%s' "$(shifu_test_format_args "$@")"
}

test_shifu_run_options_after_positionals() {
  run_test() {
    shifu_test_params @args expected -- "$@"
    actual=$(shifu_run shifu_test_options_after_positionals_cmd $args 2>&1)
    shifu_assert_strings_equal output "$expected" "$actual"
  }
  shifu_parameterize_test run_test \
  -- option_first \
     "--opt val one two" \
     "option=val one=one two=two repeated= remaining=" \
  -- option_after_positionals \
     "one two --opt val" \
     "option=val one=one two=two repeated= remaining=" \
  -- option_between_positionals \
     "one --opt val two" \
     "option=val one=one two=two repeated= remaining=" \
  -- defaults \
     "one two" \
     "option=none one=one two=two repeated= remaining=" \
  -- remaining \
     "one two three four" \
     "option=none one=one two=two repeated= remaining=[three] [four]" \
  -- option_before_remaining \
     "one two --opt val three four" \
     "option=val one=one two=two repeated= remaining=[three] [four]" \
  -- option_after_remaining \
     "one two three --opt val" \
     "option=val one=one two=two repeated= remaining=[three]" \
  -- option_between_remaining \
     "one two three --opt val four" \
     "option=val one=one two=two repeated= remaining=[three] [four]" \
  -- repeatable_interspersed \
     "-l l_one one -l l_two two" \
     "option=none one=one two=two repeated=[l_one][l_two] remaining=" \
  -- repeated_and_remaining \
     "-l l_one one -l l_two two three four" \
     "option=none one=one two=two repeated=[l_one][l_two] remaining=[three] [four]" \
  -- repeated_interleaved_in_remaining \
     "one two three -l l_one four -l l_two five" \
     "option=none one=one two=two repeated=[l_one][l_two] remaining=[three] [four] [five]" \
  -- option_equals_after_remaining \
     "one two three --opt=val four" \
     "option=val one=one two=two repeated= remaining=[three] [four]" \
  -- multiple_options_interleaved \
     "one two three -l l_one four --opt val five -l l_two" \
     "option=val one=one two=two repeated=[l_one][l_two] remaining=[three] [four] [five]" \
  -- help_after_delimiter \
     "one two three -- --help" \
     "option=none one=one two=two repeated= remaining=[three] [--help]"
}

shifu_test_remaining_no_positionals_cmd() {
  shifu_cmd_name remaining-no-positionals
  shifu_cmd_func shifu_test_remaining_no_positionals_func
  shifu_cmd_optd --opt -- VAR none "value option"
  shifu_cmd_args "remaining arguments"
}

shifu_test_remaining_no_positionals_func() {
  printf 'option=%s remaining=%s' "$VAR" "$(shifu_test_format_args "$@")"
}

test_shifu_run_options_after_remaining_no_positionals() {
  run_test() {
    shifu_test_params @args expected -- "$@"
    actual=$(shifu_run shifu_test_remaining_no_positionals_cmd $args 2>&1)
    shifu_assert_strings_equal output "$expected" "$actual"
  }
  shifu_parameterize_test run_test \
  -- interleaved \
     "r1 --opt val r2" \
     "option=val remaining=[r1] [r2]" \
  -- trailing \
     "r1 r2 --opt val" \
     "option=val remaining=[r1] [r2]" \
  -- delimiter_stops_parsing \
     "r1 -- --opt val r2" \
     "option=none remaining=[r1] [--opt] [val] [r2]"
}

test_shifu_run_defer_option_after_positional() {
  shifu_run shifu_test_root_cmd sub-two leaf-four fake -G defer_one -t test_val extra args
  shifu_assert_zero exit_code $?
  shifu_assert_strings_equal positional "$POSITIONAL_ARG" "fake"
  shifu_assert_strings_equal defer_def "$DEFER_DEF" "defer_one"
  shifu_assert_strings_equal test_arg "$TEST_ARG" "test_val"
  shifu_assert_strings_equal remaining "$leaf_four_args" "[extra] [args]"

  shifu_run shifu_test_root_cmd sub-two leaf-four fake extra -G defer_one args -t test_val
  shifu_assert_zero exit_code $?
  shifu_assert_strings_equal positional "$POSITIONAL_ARG" "fake"
  shifu_assert_strings_equal defer_def "$DEFER_DEF" "defer_one"
  shifu_assert_strings_equal test_arg "$TEST_ARG" "test_val"
  shifu_assert_strings_equal remaining "$leaf_four_args" "[extra] [args]"
}

shifu_test_end_of_options_cmd() {
  shifu_cmd_name end-of-options
  shifu_cmd_func shifu_test_end_of_options_func
  shifu_cmd_optd --opt -- VAR none "value option"
  shifu_cmd_argr ARG_ONE "first positional"
  shifu_cmd_argr ARG_TWO "second positional"
  shifu_cmd_args "remaining arguments"
}

shifu_test_end_of_options_func() {
  printf 'option=%s one=%s two=%s remaining=%s' \
    "$VAR" "$ARG_ONE" "$ARG_TWO" "$(shifu_test_format_args "$@")"
}

test_shifu_run_end_of_options() {
  run_test() {
    shifu_test_params @args expected -- "$@"
    actual=$(shifu_run shifu_test_end_of_options_cmd $args 2>&1)
    shifu_assert_strings_equal output "$expected" "$actual"
  }
  shifu_parameterize_test run_test \
  -- delimiter_noop \
     "-- one two" \
     "option=none one=one two=two remaining=" \
  -- option_before_delimiter \
     "--opt val -- one two" \
     "option=val one=one two=two remaining=" \
  -- dashes_fill_positionals \
     "-- -one -two" \
     "option=none one=-one two=-two remaining=" \
  -- known_option_as_data \
     "one -- --opt" \
     "option=none one=one two=--opt remaining=" \
  -- dash_data_to_remaining \
     "one two -- -three -four" \
     "option=none one=one two=two remaining=[-three] [-four]" \
  -- second_delimiter_is_data \
     "one two -- --" \
     "option=none one=one two=two remaining=[--]" \
  -- delimiter_first_token \
     "-- --opt val" \
     "option=none one=--opt two=val remaining=" \
  -- flags_anywhere_up_to_delimiter \
     "one --opt val -- two" \
     "option=val one=one two=two remaining=" \
  -- delimiter_after_remaining \
     "one two three -- --opt val four" \
     "option=none one=one two=two remaining=[three] [--opt] [val] [four]" \
  -- delimiter_after_remaining_with_option_before \
     "one two three --opt val -- --opt val2" \
     "option=val one=one two=two remaining=[three] [--opt] [val2]"
}

shifu_test_end_of_options_no_args_cmd() {
  shifu_cmd_name end-of-options-no-args
  shifu_cmd_func no_op
  shifu_cmd_optd --opt -- VAR none "value option"
}

test_shifu_run_no_args_extra_fails() {
  run_test() {
    shifu_test_params @cmd_args expected_error -- "$@"
    actual=$(shifu_run shifu_test_end_of_options_no_args_cmd $cmd_args 2>&1)
    shifu_assert_non_zero exit_code $?
    shifu_assert_string_contains error_message "$actual" "$expected_error"
  }
  shifu_parameterize_test run_test \
  -- bare_extra       "--opt val extra"     "Unexpected argument: extra" \
  -- after_delimiter  "--opt val -- extra"  "Unexpected argument: extra"
}

shifu_test_required_options_cmd() {
  shifu_cmd_name required-options
  shifu_cmd_subs shifu_test_leaf_three_cmd

  shifu_cmd_optr :eager: -e --eager -- EAGER_TEST "A test required eager arg"
  shifu_cmd_optr :defer: -g --defer -- DEFER_TEST "A test required deferred arg"
}

test_shifu_run_required_eager_and_defer_options() {
  run_test() {
    shifu_test_params @cmd_args expected_exit expected_error expected_help -- "$@"
    actual=$(shifu_run shifu_test_required_options_cmd $cmd_args)
    shifu_assert_equal exit_code $expected_exit $?
    shifu_assert_string_contains error_message "$actual" "$expected_error"
    shifu_assert_string_contains help "$actual" "$expected_help"
  }
  shifu_parameterize_test run_test \
  -- both_set  "-e eager leaf-three -g defer"  0  ""  "" \
  -- eager_set "-e eager leaf-three"  1  "Required option, -g/--defer, is not set for the leaf-three command"  "" \
  -- none_set  "leaf-three"  1  "Required option, -e/--eager, is not set for the required-options command"  "A test required eager arg"
}

shifu_test_option_missing_value_cmd() {
  shifu_cmd_name option-missing-value
  shifu_cmd_help "Test cmd for option without value"
  shifu_cmd_func no_op

  shifu_cmd_optd -o --option-with-value -- OPTION_VALUE default_value "Option that requires a value"
  shifu_cmd_optd -t --test-opt -- TEST_OPT test_default "Test option with value"
  shifu_cmd_args "remaining arguments"
}

test_shifu_run_option_missing_value() {
  run_test() {
    shifu_test_params option_missing_value @args -- "$@"
    expected="Option $option_missing_value requires a value"
    actual=$(shifu_run shifu_test_option_missing_value_cmd $args 2>&1)
    exit_code=$?
    shifu_assert_non_zero exit_code $exit_code
    shifu_assert_string_contains error_message "$actual" "$expected"
  }
  shifu_parameterize_test run_test \
  -- long_option      "--option-with-value"  "--option-with-value"     \
  -- short_option     "-o"                   "-o"                      \
  -- long_after_rem   "--option-with-value"  "r1 --option-with-value"  \
  -- short_after_rem  "-o"                   "r1 -o"
}

test_shifu_run_optd_equals_value() {
  run_test() {
    shifu_test_params option expected -- "$@"
    shifu_run shifu_test_all_options_cmd \
      -a req_flag_value --option-req req_option_value \
      --flag-option-req flag \
      $option \
      positional arg
    shifu_assert_zero exit_code $?
    shifu_assert_equal option_def "$OPTION_DEF" "$expected"
  }
  shifu_parameterize_test run_test \
  -- value   "--option-def=custom"     "custom" \
  -- nested  "--option-def=key=value"  "key=value" \
  -- empty   "--option-def="           ""
}

test_shifu_run_optr_equals_value() {
  run_test() {
    shifu_test_params option expected -- "$@"
    shifu_run shifu_test_all_options_cmd \
      -a req_flag_value --flag-option-req flag \
      $option \
      positional arg
    shifu_assert_zero exit_code $?
    shifu_assert_equal option_req "$OPTION_REQ" "$expected"
  }
  shifu_parameterize_test run_test \
  -- value   "--option-req=custom_req"    "custom_req" \
  -- nested  "--option-req=key=value"     "key=value" \
  -- empty   "--option-req="              ""
}

shifu_test_opto_value_cmd() {
  shifu_cmd_name colorize
  shifu_cmd_func shifu_test_opto_value_func
  shifu_cmd_opto --literal -- LITERAL none always   "literal opto"
  shifu_cmd_opto --greedy  -- GREEDY  none :greedy: "greedy opto"
  shifu_cmd_opto --strict  -- STRICT  none :strict: "strict opto"
  shifu_cmd_args "remaining help"
}

shifu_test_opto_value_func() {
  opto_remaining=$(shifu_test_format_args "$@")
}

test_shifu_run_opto_value() {
  run_test() {
    shifu_test_params @args var value bare remaining -- "$@"
    shifu_run shifu_test_opto_value_cmd $args
    shifu_assert_zero exit_code $?
    eval "shifu_assert_equal $var \"\$$var\" \"$value\""
    shifu_bare_opt "$var" && bare_result=yes || bare_result=no
    shifu_assert_equal bare "$bare_result" "$bare"
    shifu_assert_equal remaining "$opto_remaining" "$remaining"
  }
  shifu_parameterize_test run_test \
  -- literal_absent   ""                 LITERAL  none    no   ""       \
  -- literal_bare     "--literal"        LITERAL  always  yes  ""       \
  -- literal_equals   "--literal=never"  LITERAL  never   no   ""       \
  -- literal_space    "--literal one"    LITERAL  always  yes  "[one]"  \
  -- greedy_absent    ""                 GREEDY   none    no   ""       \
  -- greedy_bare      "--greedy"         GREEDY   none    yes  ""       \
  -- greedy_equals    "--greedy=never"   GREEDY   never   no   ""       \
  -- greedy_space     "--greedy one"     GREEDY   one     no   ""       \
  -- greedy_trailing  "one --greedy"     GREEDY   none    yes  "[one]"  \
  -- strict_absent    ""                 STRICT   none    no   ""       \
  -- strict_bare      "--strict"         STRICT   none    yes  ""       \
  -- strict_equals    "--strict=never"   STRICT   never   no   ""       \
  -- strict_space     "--strict one"     STRICT   none    yes  "[one]"
}

test_shifu_run_defer_and_eager_equals_value() {
  run_test() {
    shifu_test_params @cmd_args var expected -- "$@"
    shifu_run shifu_test_root_cmd $cmd_args
    shifu_assert_zero exit_code $?
    eval "shifu_assert_equal $var \"\$$var\" \"$expected\""
  }
  shifu_parameterize_test run_test \
  -- defer  "sub-two leaf-three -g --defer-def=defer_one one two" \
            DEFER_DEF "defer_one" \
  -- eager  "sub-two --eager-test=eager leaf-three one two" \
            EAGER_TEST "eager"
}

test_shifu_run_optb_equals_errors() {
  actual=$(shifu_run shifu_test_all_options_cmd \
    -a req_flag_value --option-req req_option_value \
    --flag-option-req flag \
    --option-bin=bad_value \
    positional arg 2>&1)
  shifu_assert_non_zero exit_code $?
  shifu_assert_string_contains error_message "$actual" "Invalid option"
}

test_shifu_run_bad_first_cmd() {
  expected="$(
    echo 'Unknown command: bad'
    printf 'Test root cmd help

Usage
  root [OPTIONS] SUBCOMMAND

Subcommands
  sub-one
    Test sub one cmd help
  sub-two
    Test sub two cmd help

Options
  -h, --help
    Show this help'
  )"
  actual=$(shifu_run shifu_test_root_cmd bad sub-one leaf-two one two 2>&1)
  shifu_assert_non_zero exit_code $?
  shifu_assert_strings_equal error_message "$expected" "$actual"
}

test_shifu_run_bad_sub_cmd() {
  expected="$(
    echo 'Unknown command: sub-bad'
    printf 'Test sub one cmd help

Usage
  sub-one [OPTIONS] SUBCOMMAND

Subcommands
  leaf-one
    Test leaf one cmd help
  leaf-two
    Test leaf two cmd help

Options
  -h, --help
    Show this help'
  )"
  actual=$(shifu_run shifu_test_root_cmd sub-one sub-bad one two 2>&1)
  shifu_assert_non_zero exit_code $?
  shifu_assert_strings_equal error_message "$expected" "$actual"
}

test_shifu_run_bad_leaf_cmd() {
  expected="$(
    echo 'Unknown command: leaf-bad'
    printf 'Test sub two cmd help

Usage
  sub-two [OPTIONS] SUBCOMMAND

Subcommands
  leaf-three
    Test leaf three cmd help
  leaf-four
    Test leaf four cmd help

Options
  -e, --eager-test [EAGER_TEST]
    A test eager arg
    Env Var: EAGER_TEST_ENV
    Default: eager-test
    Allowed: eager, option, test
  -h, --help
    Show this help'
  )"
  actual=$(shifu_run shifu_test_root_cmd sub-two leaf-bad one two 2>&1)
  shifu_assert_non_zero exit_code $?
  shifu_assert_strings_equal error_message "$expected" "$actual"
}

test_shifu_run_bad_cmd_defer_and_eager_arg() {
  expected="$(
    echo 'Invalid option: -g'
    printf 'Test sub two cmd help

Usage
  sub-two [OPTIONS] SUBCOMMAND

Subcommands
  leaf-three
    Test leaf three cmd help
  leaf-four
    Test leaf four cmd help

Options
  -e, --eager-test [EAGER_TEST]
    A test eager arg
    Env Var: EAGER_TEST_ENV
    Default: eager-test
    Allowed: eager, option, test
  -h, --help
    Show this help'
  )"
  actual=$(shifu_run shifu_test_root_cmd sub-two -e eager -g leaf-three one two)
  shifu_assert_non_zero exit_code $?
  shifu_assert_strings_equal error_message "$expected" "$actual"
}

test_shifu_run_option_after_positional() {
  shifu_run shifu_test_leaf_four_cmd test -t fake
  shifu_assert_zero exit_code $?
  shifu_assert_strings_equal positional "$POSITIONAL_ARG" "test"
  shifu_assert_strings_equal test_arg "$TEST_ARG" "fake"
  shifu_assert_empty remaining "$leaf_four_args"
}

test_shifu_run_option_before_remaining() {
  shifu_run shifu_test_leaf_four_cmd fake -t test positional
  shifu_assert_zero exit_code $?
  shifu_assert_strings_equal positional "$POSITIONAL_ARG" "fake"
  shifu_assert_strings_equal test_arg "$TEST_ARG" "test"
  shifu_assert_strings_equal remaining "$leaf_four_args" "[positional]"
}

test_shifu_run_args_invalid_option() {
  expected=$(
    echo 'Invalid option: --invalid'
    printf 'Test root cmd help

Usage
  root [OPTIONS] SUBCOMMAND

Subcommands
  sub-one
    Test sub one cmd help
  sub-two
    Test sub two cmd help

Options
  -h, --help
    Show this help'
  )
  actual=$(shifu_run shifu_test_root_cmd --invalid other -t 2>&1)
  shifu_assert_strings_equal error_message "$expected" "$actual"
}

shifu_test_bad_positional_defer_arg_cmd() {
  shifu_cmd_name bad-defer
  shifu_cmd_subs no_op_cmd

  shifu_cmd_argr bad_positional "Bad help"
}

test_shifu_run_bad_positional_defer_arg_cmd() {
  expected='Validation error (1):
* shifu_test_bad_positional_defer_arg_cmd: positional arguments can only be used in leaf commands'
  actual=$(shifu_run shifu_test_bad_positional_defer_arg_cmd --shifu-validate 2>&1)
  shifu_assert_non_zero exit_code $?
  shifu_assert_strings_equal error_message "$expected" "$actual"
}

shifu_test_bad_positional_eager_arg_cmd() {
  shifu_cmd_name bad-eager
  shifu_cmd_subs no_op_cmd

  shifu_cmd_argr bad_positional "Bad help"
}

test_shifu_run_bad_positional_eager_arg_cmd() {
  expected='Validation error (1):
* shifu_test_bad_positional_eager_arg_cmd: positional arguments can only be used in leaf commands'
  actual=$(shifu_run shifu_test_bad_positional_eager_arg_cmd --shifu-validate 2>&1)
  shifu_assert_non_zero exit_code $?
  shifu_assert_strings_equal error_message "$expected" "$actual"
}

shifu_test_bad_missing_mode_cmd() {
  shifu_cmd_name bad-mode
  shifu_cmd_subs no_op_cmd

  shifu_cmd_optd -o --opt -- VAR default "Missing mode"
}

test_shifu_run_bad_missing_mode() {
  expected='Validation error (1):
* shifu_test_bad_missing_mode_cmd: mode :eager: or :defer: required in non-leaf commands'
  actual=$(shifu_run shifu_test_bad_missing_mode_cmd --shifu-validate 2>&1)
  shifu_assert_non_zero exit_code $?
  shifu_assert_strings_equal error_message "$expected" "$actual"
}

shifu_test_bad_flag_format_cmd() {
  shifu_cmd_name bad-flag
  shifu_cmd_func no_op

  shifu_cmd_optd oops -- VAR default "Flag without dash"
}

test_shifu_run_bad_flag_format() {
  expected="Validation error (1):
* shifu_test_bad_flag_format_cmd: option flags must start with - or --, got 'oops'"
  actual=$(shifu_run shifu_test_bad_flag_format_cmd --shifu-validate 2>&1)
  shifu_assert_non_zero exit_code $?
  shifu_assert_strings_equal error_message "$expected" "$actual"
}

test_shifu_validate_flag_invalid() {
  run_test() {
    shifu_test_params flag expected -- "$@"
    actual=$(_shifu_validate_flag "$flag" 2>&1)
    shifu_assert_non_zero exit_code $?
    shifu_assert_strings_equal error_message "$expected" "$actual"
  }
  shifu_parameterize_test run_test \
  -- no_dash             "flag"           "option flags must start with - or --, got 'flag'" \
  -- bare_dash           "-"              "invalid option flag, got '-'" \
  -- glob_question_mark  "-?"             "invalid character in option flag, got '-?'" \
  -- glob_star           "--*"            "invalid character in option flag, got '--*'" \
  -- glob_bracket        "--[flag-name]"  "invalid character in option flag, got '--[flag-name]'" \
  -- case_pipe           "--flag|name"    "invalid character in option flag, got '--flag|name'" \
  -- case_left_paren     "--flag(name"    "invalid character in option flag, got '--flag(name'" \
  -- case_right_paren    "--flag)name"    "invalid character in option flag, got '--flag)name'" \
  -- shell_dollar        '--flag$name'    'invalid character in option flag, got '\''--flag$name'\''' \
  -- shell_quote         "--flag'name"    "invalid character in option flag, got '--flag'name'" \
  -- shell_backslash     '--flag\name'    'invalid character in option flag, got '\''--flag\name'\''' \
  -- shell_semicolon     "--flag;name"    "invalid character in option flag, got '--flag;name'" \
  -- printf_percent      "--flag%name"    "invalid character in option flag, got '--flag%name'" \
  -- equals              "--flag=name"    "invalid character in option flag, got '--flag=name'" \
  -- space               "--flag name"    "invalid character in option flag, got '--flag name'"
}

test_shifu_validate_flag_bare_double_dash() {
  expected="invalid option flag, got '--'"
  actual=$(_shifu_validate_flag "--" 2>&1)
  shifu_assert_non_zero exit_code $?
  shifu_assert_strings_equal error_message "$expected" "$actual"
}

test_shifu_validate_flag_valid() {
  run_test() {
    shifu_test_params flag -- "$@"
    actual=$(_shifu_validate_flag "$flag" 2>&1)
    shifu_assert_zero exit_code $?
    shifu_assert_empty output "$actual"
  }
  shifu_parameterize_test run_test \
  -- short_letter            "-a" \
  -- short_digit             "-1" \
  -- single_dash_multi_char  "-flagname" \
  -- long_hyphen             "--flag-name" \
  -- long_underscore         "--flag_name" \
  -- long_dot                "--flag.name"
}

test_shifu_help() {
  _shifu_setup
  expected='Test cmd all help

These are all the fancy things you can do with the all command

Usage
  all [OPTIONS] POSITIONAL_ARG_1 POSITIONAL_ARG_2 ...[REMAINING]

Arguments
  POSITIONAL_ARG_1
    positional argument one help
    Allowed: positional, arg, one
  POSITIONAL_ARG_2
    positional argument two help
  REMAINING
    remaining arguments help

Options
  -f
    binary flag help
    Default: 0, set: 1
  -a FLAG_REQ
    required flag help
    Required
  -d [FLAG_DEF]
    default argument flag help
    Default: def_flag
  --option-bin
    binary option help
    Default: 0, set: 1
  --option-req OPTION_REQ
    required option help
    Required
  --option-def [OPTION_DEF]
    default argument option help
    Default: def_opt
  --option-opto [OPTION_OPTO]
    optional value option help
    Default: def_opto
  -F, --flag-option-bin
    binary flag/option help
    Default: 0, set: 1
  -A, --flag-option-req FLAG_OPTION_REQ
    required flag/option help
    Required
    Allowed: flag, option, arg
  -D, --flag-option-def [FLAG_OPTION_DEF]
    default argument flag/option help
    Default: def_flag_opt
  -h, --help
    Show this help'
  actual=$(_shifu_help shifu_test_all_options_cmd 1 2>&1)
  shifu_assert_non_zero exit_code $?
  shifu_assert_strings_equal help_message "$expected" "$actual"
}

test_shifu_help_subcommands() {
  expected='Test root cmd help

Usage
  root [OPTIONS] SUBCOMMAND

Subcommands
  sub-one
    Test sub one cmd help
  sub-two
    Test sub two cmd help

Options
  -h, --help
    Show this help'
  actual=$(shifu_run shifu_test_root_cmd -h)
  shifu_assert_strings_equal help_message "$expected" "$actual"
}

test_shifu_help_defer() {
  expected='Test leaf three cmd help

Usage
  leaf-three [OPTIONS] ...[REMAINING]

Arguments
  REMAINING
    remaining argument help

Options
  -g, --defer-bin
    A test deferred binary arg
    Default: false, set: true
  -G, --defer-def [DEFER_DEF]
    A test deferred default arg
    Env Var: DEFER_DEF_ENV
    Default: defer_def
    Allowed: defer_one, defer_two, defer_three
  -h, --help
    Show this help'
  actual=$(shifu_run shifu_test_root_cmd sub-two leaf-three -h 2>&1)
  shifu_assert_strings_equal help_message "$expected" "$actual"
}

test_shifu_complete() {
  run_test() {
    shifu_test_params cmd @complete_args expected -- "$@"
    actual=$(_shifu_complete $cmd --shifu-complete $complete_args)
    shifu_assert_strings_equal completion "$expected" "$actual"
  }
  shifu_parameterize_test run_test \
  -- subcommands \
     shifu_test_root_cmd "cur_word" "sub-one sub-two" \
  -- nested_subcommands \
     shifu_test_root_cmd "cur_word sub-one" "leaf-one leaf-two" \
  -- func_args_option_enum \
     shifu_test_all_options_cmd "cur_word -f -A" "flag option arg" \
  -- func_args_positional_enum \
     shifu_test_all_options_cmd "cur_word -f -A flag" \
     "positional arg one" \
  -- func_args_positional_enum_eq_long \
     shifu_test_all_options_cmd "cur_word -f --flag-option-req=flag" \
     "positional arg one" \
  -- func_args_positional_enum_eq_short \
     shifu_test_all_options_cmd "cur_word -f -A=flag" \
     "positional arg one" \
  -- func_args_option_func \
     shifu_test_all_options_cmd "cur_word -f -D" \
     "flag option default" \
  -- func_args_positional_func \
     shifu_test_all_options_cmd "cur_word -f one" \
     "positional arg two" \
  -- func_args_remaining_func \
     shifu_test_all_options_cmd "cur_word one two" "remaining args" \
  -- func_args_eager_func \
     shifu_test_root_cmd "cur_word sub-two -e" "eager option test" \
  -- func_args_eager_func_bad \
     shifu_test_root_cmd "cur_word -e" "" \
  -- func_args_options \
     shifu_test_all_options_cmd "--op" \
     "--option-bin --option-req --option-def --option-opto" \
  -- func_args_flags \
     shifu_test_all_options_cmd "-f" "-f" \
  -- func_args_flag_options \
     shifu_test_all_options_cmd "--flag" \
     "--flag-option-bin --flag-option-req --flag-option-def" \
  -- single_dash_double_dash_only \
     shifu_test_all_options_cmd "-" \
     "--option-bin --option-req --option-def --option-opto --flag-option-bin --flag-option-req --flag-option-def --help" \
  -- options_only_when_dash \
     shifu_test_all_options_cmd "cur_word" "positional arg one" \
  -- defer_option_names \
     shifu_test_root_cmd "--defer sub-one leaf-one" \
     "--defer-bin --defer-def" \
  -- defer_option_names_no_func \
     shifu_test_root_cmd "--defer sub-one" "" \
  -- eager_option_names_on_sub \
     shifu_test_root_cmd "--eager sub-two" "--eager-test" \
  -- defer_option_values \
     shifu_test_root_cmd "cur_word sub-one leaf-one -G" \
     "defer_one defer_two defer_three" \
  -- defer_option_values_no_func \
     shifu_test_root_cmd "cur_word sub-one -G" "" \
  -- defer_option_values_at_root \
     shifu_test_root_cmd "cur_word -G" "" \
  -- defer_option_func_values \
     shifu_test_root_cmd "cur_word sub-one leaf-one -S" \
     "sub_defer_one sub_defer_two sub_defer_three" \
  -- defer_option_func_values_none \
     shifu_test_root_cmd "cur_word sub-one -S" "" \
  -- subcmds_after_eager_optb \
     shifu_test_eager_bin_cmd "cur_word -b" \
     "leaf-three leaf-four" \
  -- subcmds_after_eager_optd \
     shifu_test_root_cmd "cur_word sub-two -e some_value" \
     "leaf-three leaf-four" \
  -- subcmds_after_eager_optr \
     shifu_test_required_options_cmd "cur_word -e some_value" \
     "leaf-three" \
  -- subcmds_after_multi_eager \
     shifu_test_sub_multi_eager_cmd "cur_word -b -d some_value" \
     "leaf-three leaf-four" \
  -- leaf_options_through_eager_parent \
     shifu_test_root_cmd "--f sub-two -e some_value leaf-four" \
     "--fake-arg" \
  -- defer_values_through_eager_parent \
     shifu_test_root_cmd "cur_word sub-two -e some_value leaf-four -G" \
     "defer_one defer_two defer_three" \
  -- nested_eager_at_multiple_levels \
     shifu_test_eager_root_cmd "cur_word -r root_one sub-multi-eager -b -d data_one" \
     "leaf-three leaf-four" \
  -- subcmds_after_eager_equals \
     shifu_test_root_cmd "cur_word sub-two --eager-test=some_value" \
     "leaf-three leaf-four" \
  -- leaf_options_through_equals_arg \
     shifu_test_root_cmd "--f sub-two --eager-test=some_value leaf-four" \
     "--fake-arg" \
  -- option_value_after_positional \
     shifu_test_all_options_cmd "cur_word one -A" \
     "flag option arg" \
  -- second_positional_after_option \
     shifu_test_all_options_cmd "cur_word one -f" \
     "positional arg two" \
  -- option_names_after_positional \
     shifu_test_all_options_cmd "--flag one" \
     "--flag-option-bin --flag-option-req --flag-option-def" \
  -- remaining_after_positionals \
     shifu_test_all_options_cmd "cur_word one two r1" \
     "remaining args" \
  -- defer_value_after_positional \
     shifu_test_root_cmd "cur_word sub-two leaf-four fake -G" \
     "defer_one defer_two defer_three" \
  -- option_interleaved_between_positionals \
     shifu_test_all_options_cmd "cur_word one -A flag two" \
     "remaining args" \
  -- delimiter_not_counted_as_positional \
     shifu_test_all_options_cmd "cur_word -- one" \
     "positional arg two" \
  -- no_option_names_after_delimiter \
     shifu_test_all_options_cmd "cur_word one --" \
     "positional arg two" \
  -- dash_current_word_after_delimiter \
     shifu_test_all_options_cmd "-A --" \
     "positional arg one" \
  -- known_option_as_data_after_delimiter \
     shifu_test_all_options_cmd "cur_word one -- -two" \
     "remaining args" \
  -- remaining_after_data_positional \
     shifu_test_all_options_cmd "cur_word one -- --two extra" \
     "remaining args" \
  -- remaining_source_after_delimiter \
     shifu_test_all_options_cmd "cur_word one two --" \
     "remaining args" \
  -- positional_after_bundle \
     shifu_test_bundle_cmd "cur_word -ab" \
     "one two three" \
  -- positional_after_long_bundle \
     shifu_test_bundle_cmd "cur_word -abc" \
     "one two three" \
  -- positional_after_exact_multi \
     shifu_test_bundle_cmd "cur_word -readonly" \
     "one two three" \
  -- subcmds_after_eager_bundle \
     shifu_test_eager_root_cmd "cur_word sub-multi-eager -bc" \
     "leaf-three leaf-four" \
  -- positional_after_attached \
     shifu_test_bundle_cmd "cur_word -otwo" \
     "one two three" \
  -- positional_after_attached_bundle \
     shifu_test_bundle_cmd "cur_word -abotwo" \
     "one two three"
}

test_shifu_bash_comp_words() {
  [ -n "${BASH_VERSION:-}" ] || shifu_skip_test
  eval "$(shifu_run shifu_test_all_options_cmd --tab-completion bash)"
  run_test() {
    shifu_test_params line cur words -- "$@"
    COMP_LINE="$line"; COMP_POINT="${#line}"  # cursor at end of line
    _shifu_comp_words
    shifu_assert_strings_equal cur "$cur" "$shifu_comp_cur"
    shifu_assert_strings_equal words "$words" "${shifu_comp_words[*]}"
  }
  shifu_parameterize_test run_test \
  -- space_empty     "all -a "                     ""      "-a" \
  -- partial         "all -a part"                 "part"  "-a" \
  -- eq_empty        "all --option-def="           ""      "--option-def" \
  -- eq_partial      "all --option-def=part"       "part"  "--option-def" \
  -- short_eq        "all -d=part"                 "part"  "-d" \
  -- short_eq_empty  "all -d="                     ""      "-d" \
  -- eq_nested       "all --option-def=a=b"        "a=b"   "--option-def" \
  -- eq_preceding    "all -a x --option-def=part"  "part"  "-a x --option-def"
}

test_shifu_zsh_comp_words() {
  [ -n "${ZSH_VERSION:-}" ] || shifu_skip_test
  # discard the "command not found: compdef"
  eval "$(shifu_run shifu_test_all_options_cmd --tab-completion zsh)" 2>/dev/null
  run_test() {
    shifu_test_params @wordline current expected_cur expected_words -- "$@"
    eval 'words=( $wordline )'  # array literal hidden from the ash/dash parsers
    CURRENT=$current
    _shifu_comp_words
    shifu_assert_strings_equal cur "$expected_cur" "$shifu_comp_cur"
    shifu_assert_strings_equal words "$expected_words" "${shifu_comp_words[*]}"
  }
  shifu_parameterize_test run_test \
  -- partial         "all -a part"                 3  "part"  "-a" \
  -- eq_empty        "all --option-def="           2  ""      "--option-def" \
  -- eq_partial      "all --option-def=part"       2  "part"  "--option-def" \
  -- short_eq        "all -d=part"                 2  "part"  "-d" \
  -- short_eq_empty  "all -d="                     2  ""      "-d" \
  -- eq_nested       "all --option-def=a=b"        2  "a=b"   "--option-def" \
  -- eq_preceding    "all -a x --option-def=part"  4  "part"  "-a x --option-def"
}

test_shifu_complete_single_dash_with_config_shows_all_options() {
  shifu_complete_single_dash_options=true
  expected="-f -a -d --option-bin --option-req --option-def --option-opto -F --flag-option-bin -A --flag-option-req -D --flag-option-def -h --help"
  actual=$(_shifu_complete shifu_test_all_options_cmd --shifu-complete -)
  shifu_assert_strings_equal completion "$expected" "$actual"
}

shifu_test_path_files_cmd() {
  shifu_cmd_name path-files
  shifu_cmd_func no_op
  shifu_cmd_optd -f --file -- FILE_ARG file_default "File argument"
  shifu_cmd_valp :files:
  shifu_cmd_argr PATH_ARG "Path argument"
  shifu_cmd_valp :files:
}

shifu_test_path_dirs_cmd() {
  shifu_cmd_name path-dirs
  shifu_cmd_func no_op
  shifu_cmd_optd -d --dir -- DIR_ARG dir_default "Directory argument"
  shifu_cmd_valp :dirs:
}

shifu_test_path_glob_cmd() {
  shifu_cmd_name path-glob
  shifu_cmd_func no_op
  shifu_cmd_optd -g --glob -- GLOB_ARG glob_default "Glob argument"
  shifu_cmd_valp :glob: "*.txt"
}

shifu_test_path_glob_no_pattern_cmd() {
  shifu_cmd_name path-glob-no-pattern
  shifu_cmd_func no_op
  shifu_cmd_optd -g --glob -- GLOB_ARG glob_default "Glob argument"
  shifu_cmd_valp :glob:
}

shifu_test_defer_path_files_cmd() {
  shifu_cmd_name defer-path-files
  shifu_cmd_subs shifu_test_leaf_one_cmd
  shifu_cmd_optd :defer: -c --config -- CONFIG config_default "Config file"
  shifu_cmd_valp :files:
}

shifu_test_defer_path_dirs_cmd() {
  shifu_cmd_name defer-path-dirs
  shifu_cmd_subs shifu_test_leaf_one_cmd
  shifu_cmd_optd :defer: -d --dir -- DIR_ARG dir_default "Directory argument"
  shifu_cmd_valp :dirs:
}

shifu_test_defer_path_glob_cmd() {
  shifu_cmd_name defer-path-glob
  shifu_cmd_subs shifu_test_leaf_one_cmd
  shifu_cmd_optd :defer: -g --glob -- GLOB_ARG glob_default "Glob argument"
  shifu_cmd_valp :glob: "*.txt"
}

shifu_test_defer_path_glob_no_pattern_cmd() {
  shifu_cmd_name defer-path-glob-no-pattern
  shifu_cmd_subs shifu_test_leaf_one_cmd
  shifu_cmd_optd :defer: -g --glob -- GLOB_ARG glob_default "Glob argument"
  shifu_cmd_valp :glob:
}

shifu_test_eager_bin_cmd() {
  shifu_cmd_name eager-bin
  shifu_cmd_help "Test cmd with eager bin"
  shifu_cmd_subs shifu_test_leaf_three_cmd shifu_test_leaf_four_cmd

  shifu_cmd_optb :eager: -b --bin-flag -- BIN_FLAG false true "A test eager bin flag"
}

shifu_test_eager_root_cmd() {
  shifu_cmd_name eager-root
  shifu_cmd_help "Test root with eager option"
  shifu_cmd_subs shifu_test_sub_multi_eager_cmd shifu_test_leaf_three_cmd

  shifu_cmd_optd :eager: -r --eager-root -- EAGER_ROOT eager_root "A test eager root option"
  shifu_cmd_vale root_one root_two root_three
}

shifu_test_sub_multi_eager_cmd() {
  shifu_cmd_name sub-multi-eager
  shifu_cmd_help "Test sub with multiple eager options"
  shifu_cmd_subs shifu_test_leaf_three_cmd shifu_test_leaf_four_cmd

  shifu_cmd_optb :eager: -b --bin-opt -- BIN_OPT false true "A test eager binary option"
  shifu_cmd_optb :eager: -c --alt-opt -- ALT_OPT false true "A second test eager binary option"
  shifu_cmd_optd :eager: -d --def-opt -- DEF_OPT default "A test eager default option"
  shifu_cmd_vale data_one data_two data_three
}


test_shifu_complete_path() {
  run_test() {
    shifu_test_params cmd @complete_args expected -- "$@"
    actual=$(_shifu_complete "$cmd" --shifu-complete cur_word $complete_args)
    shifu_assert_strings_equal completion "$expected" "$actual"
  }
  shifu_parameterize_test run_test \
  -- eager_files_option     shifu_test_path_files_cmd           "-f"           "SHIFU_COMP_PATH_FILES" \
  -- eager_files_positional shifu_test_path_files_cmd           "-f filled"    "SHIFU_COMP_PATH_FILES" \
  -- eager_dirs             shifu_test_path_dirs_cmd            "-d"           "SHIFU_COMP_PATH_DIRS" \
  -- eager_glob             shifu_test_path_glob_cmd            "-g"           "SHIFU_COMP_PATH_GLOB:*.txt" \
  -- eager_glob_no_pattern  shifu_test_path_glob_no_pattern_cmd "-g"           "" \
  -- defer_files            shifu_test_defer_path_files_cmd     "leaf-one -c"  "SHIFU_COMP_PATH_FILES" \
  -- defer_files_no_sub     shifu_test_defer_path_files_cmd     "-c"           "" \
  -- defer_dirs             shifu_test_defer_path_dirs_cmd      "leaf-one -d"  "SHIFU_COMP_PATH_DIRS" \
  -- defer_dirs_no_sub      shifu_test_defer_path_dirs_cmd      "-d"           "" \
  -- defer_glob             shifu_test_defer_path_glob_cmd      "leaf-one -g"  "SHIFU_COMP_PATH_GLOB:*.txt" \
  -- defer_glob_no_sub      shifu_test_defer_path_glob_cmd      "-g"           "" \
  -- defer_glob_no_pattern  shifu_test_defer_path_glob_no_pattern_cmd "leaf-one -g" ""
}

shifu_test_bad_multiple_completions_single_arg_cmd() {
  shifu_cmd_name bad-multi-arg-completion
  shifu_cmd_func no_op

  shifu_cmd_argr positional "Bad help"
  shifu_cmd_vale one two
  shifu_cmd_valf make_fake_positional_completions
}

test_shifu_bad_multiple_cmd_args_complete_calls() {
  expected='Validation error (1):
* shifu_test_bad_multiple_completions_single_arg_cmd: can only add one value function per argument'
  actual=$(shifu_run shifu_test_bad_multiple_completions_single_arg_cmd --shifu-validate 2>&1)
  shifu_assert_non_zero exit_code $?
  shifu_assert_strings_equal completion "$expected" "$actual"
}

test_shifu_validate_var_name() {
  run_test() {
    shifu_test_params var expected_exit expected_output -- "$@"
    actual=$(_shifu_validate_var_name "$var")
    shifu_assert_equal exit_code $expected_exit $?
    shifu_assert_strings_equal output "$expected_output" "$actual"
  }
  shifu_parameterize_test run_test \
  -- good_var  good_var  0  "" \
  -- bad_var   bad-var   1  "invalid variable name 'bad-var'"
}

test_shifu_case_loop_error() {
  shifu_case_stmt="case \"\$1\" in *) ;; esac"
  actual=$(SHIFU_DEBUG_CASE=0 _shifu_case_loop_error 2>&1)
  shifu_assert_non_zero exit_code $?
  shifu_assert_strings_equal message "Internal error" "$actual"
}

test_shifu_case_loop_error_with_debug() {
  shifu_case_stmt='case "$1" in test-pattern) ;; esac'
  actual=$(_shifu_case_loop_error 2>&1)
  shifu_assert_string_contains output "$actual" 'case "$1" in test-pattern) ;; esac'
}

test_shifu_case_eval_error() {
  shifu_case_stmt="case \"\$1\" in bad-syntax"
  actual=$(SHIFU_DEBUG_CASE=0 _shifu_case_eval_error 2>&1)
  shifu_assert_non_zero exit_code $?
  shifu_assert_strings_equal message "Internal error" "$actual"
}

test_shifu_case_eval_error_with_debug() {
  shifu_case_stmt='case "$1" in test-syntax-pattern'
  actual=$(_shifu_case_eval_error 2>&1)
  shifu_assert_string_contains output "$actual" 'case "$1" in test-syntax-pattern'
}

test_shifu_complete_bad_case_stmt_exits_silently() {
  actual=$(_shifu_complete shifu_test_root_cmd --shifu-complete "" -g 2>&1)
  exit_code=$?
  shifu_assert_non_zero exit_code $exit_code
  shifu_assert_empty output "$actual"
}

test_shifu_complete_help_flags() {
  run_test() {
    shifu_test_params help_flags cur_word expected -- "$@"
    shifu_help_flags="$help_flags"
    actual=$(_shifu_complete shifu_test_all_options_cmd --shifu-complete $cur_word)
    shifu_assert_strings_equal completion "$expected" "$actual"
  }
  shifu_parameterize_test run_test \
  -- default  "-h --help"  "--hel"  "--help" \
  -- custom   "--info"     "--inf"  "--info" \
  -- empty    ""           "--hel"  ""
}

test_shifu_complete_help_flags_short() {
  shifu_complete_single_dash_options=true
  actual=$(_shifu_complete shifu_test_all_options_cmd --shifu-complete -h)
  shifu_assert_strings_equal completion "-h" "$actual"
}

test_shifu_help_text_configurable_flags() {
  run_test() {
    shifu_test_params help_flags expected_contains expected_not_contains -- "$@"
    shifu_help_flags="$help_flags"
    _shifu_setup
    actual=$(_shifu_help shifu_test_all_options_cmd 0 2>&1)
    shifu_assert_string_contains contains "$actual" "$expected_contains"
    shifu_assert_string_not_contains not_contains "$actual" "$expected_not_contains"
  }
  shifu_parameterize_test run_test \
  -- custom_flag_shown   "--info"     "--info"            "-h, --help" \
  -- default_flag_shown  "-h --help"  "-h, --help"        "--info" \
  -- empty_no_help_line  ""           "binary flag help"  "Show this help"
}

test_shifu_run_configurable_help_flags() {
  run_test() {
    shifu_test_params help_flags flag expected -- "$@"
    shifu_help_flags="$help_flags"
    actual=$(shifu_run shifu_test_root_cmd sub-one leaf-one $flag 2>&1)
    shifu_assert_string_contains output "$actual" "$expected"
  }
  shifu_parameterize_test run_test \
  -- custom_flag              "--info"  "--info"  "Test leaf one cmd help" \
  -- removed_default_invalid  "--help"  "-h"      "Invalid option: -h" \
  -- empty_disables_help      ""        "--help"  "Invalid option: --help"
}

test_shifu_help_case_pattern() {
  run_test() {
    shifu_test_params help_flags expected -- "$@"
    shifu_help_flags="$help_flags"
    _shifu_help_case_pattern
    shifu_assert_strings_equal pattern "$expected" "$shifu_help_pattern"
  }
  shifu_parameterize_test run_test \
  -- default  "-h --help"  "-h|--help" \
  -- single   "--help"     "--help" \
  -- empty    ""           ""
}

test_shifu_help_display_flags() {
  run_test() {
    shifu_test_params help_flags expected -- "$@"
    shifu_help_flags="$help_flags"
    _shifu_help_display_flags
    shifu_assert_strings_equal display "$expected" "$shifu_help_display"
  }
  shifu_parameterize_test run_test \
  -- default  "-h --help"  "-h, --help" \
  -- single   "--help"     "--help" \
  -- empty    ""           ""
}

test_shifu_help_flags_validation() {
  run_test() {
    shifu_test_params help_flags expected -- "$@"
    shifu_help_flags="$help_flags"
    actual=$(shifu_run shifu_test_root_cmd --shifu-validate 2>&1)
    shifu_assert_strings_equal error_message "Validation error (1):
* shifu_help_flags: $expected" "$actual"
  }
  shifu_parameterize_test run_test \
  -- no_dash        "help"     "option flags must start with - or --, got 'help'" \
  -- glob_question  "-?"       "invalid character in option flag, got '-?'" \
  -- glob_star      "--*"      "invalid character in option flag, got '--*'" \
  -- glob_bracket   "--[abc]"  "invalid character in option flag, got '--[abc]'"
}

test_shifu_itr_list_empty() {
  ITEM_LIST=""
  count=0
  while shifu_itr_list ITEM; do
    count=$((count + 1))
  done
  shifu_assert_equal count 0 $count
}

test_shifu_itr_list_single() {
  ITEM_LIST=""
  _shifu_append_list ITEM_LIST "alpha"
  result=""
  while shifu_itr_list ITEM; do
    result="$result$ITEM,"
  done
  shifu_assert_strings_equal items "alpha," "$result"
}

test_shifu_itr_list_multiple() {
  ITEM_LIST=""
  _shifu_append_list ITEM_LIST "a"
  _shifu_append_list ITEM_LIST "b"
  _shifu_append_list ITEM_LIST "c"
  result=""
  while shifu_itr_list ITEM; do
    result="$result$ITEM,"
  done
  shifu_assert_strings_equal items "a,b,c," "$result"
}

test_shifu_itr_list_glob_chars() {
  ITEM_LIST=""
  _shifu_append_list ITEM_LIST "first"
  _shifu_append_list ITEM_LIST "a[bc]"
  result=""
  while shifu_itr_list ITEM; do
    result="$result$ITEM,"
  done
  shifu_assert_strings_equal items "first,a[bc]," "$result"
}

test_shifu_itr_list_reiterate() {
  ITEM_LIST=""
  _shifu_append_list ITEM_LIST "a"
  _shifu_append_list ITEM_LIST "b"

  pass1=""
  while shifu_itr_list ITEM; do
    pass1="$pass1$ITEM,"
  done

  pass2=""
  while shifu_itr_list ITEM; do
    pass2="$pass2$ITEM,"
  done

  shifu_assert_strings_equal first  "a,b," "$pass1"
  shifu_assert_strings_equal second "a,b," "$pass2"
}

shifu_test_list_optd_cmd() {
  shifu_cmd_name list-optd
  shifu_cmd_func shifu_test_list_optd_func
  shifu_cmd_optd -i --item -- ITEM... "" "list of items"
}

shifu_test_list_optd_w_default_cmd() {
  shifu_cmd_name list-optd-default
  shifu_cmd_func shifu_test_list_optd_func
  shifu_cmd_optd -i --item -- ITEM... "zero" "list of items"
}

shifu_test_list_optr_cmd() {
  shifu_cmd_name list-optr
  shifu_cmd_func shifu_test_list_optd_func
  shifu_cmd_optr -i --item -- ITEM... "list of items"
}

shifu_test_list_optd_func() {
  result=""
  while shifu_itr_list ITEM; do
    result="$result$ITEM,"
  done
  echo "$result"
}

test_shifu_run_repeatable_option() {
  run_test() {
    shifu_test_params cmd @cmd_args expected -- "$@"
    actual=$(shifu_run $cmd $cmd_args 2>&1)
    shifu_assert_zero exit_code $?
    shifu_assert_strings_equal output "$expected" "$actual"
  }
  shifu_parameterize_test run_test \
  -- no_args          shifu_test_list_optd_cmd            ""                    "" \
  -- single           shifu_test_list_optd_cmd            "--item one"          "one," \
  -- multiple         shifu_test_list_optd_cmd            "--item a -i b -i c"  "a,b,c," \
  -- attached         shifu_test_list_optd_cmd            "-ione -itwo"         "one,two," \
  -- long_equals      shifu_test_list_optd_cmd            "--item=one"          "one," \
  -- short_equals     shifu_test_list_optd_cmd            "-i=one"              "one," \
  -- default_no_args  shifu_test_list_optd_w_default_cmd  ""                    "zero," \
  -- default_w_args   shifu_test_list_optd_w_default_cmd  "-i one"              "zero,one," \
  -- optr_single      shifu_test_list_optr_cmd            "--item one"          "one," \
  -- optr_multiple    shifu_test_list_optr_cmd            "--item a -i b -i c"  "a,b,c," \
  -- optr_attached    shifu_test_list_optr_cmd            "-ione -itwo"         "one,two," \
  -- optr_long_eq     shifu_test_list_optr_cmd            "--item=one"          "one," \
  -- optr_short_eq    shifu_test_list_optr_cmd            "-i=one"              "one,"
}

test_shifu_run_optr_list_empty_value() {
  actual=$(shifu_run shifu_test_list_optr_cmd --item "" 2>&1)
  shifu_assert_zero exit_code $?
  shifu_assert_strings_equal output "," "$actual"
}

test_shifu_run_optr_list_stale_env() {
  actual=$(ITEM_LIST="stale#=|=#'" shifu_run shifu_test_list_optr_cmd 2>&1)
  shifu_assert_non_zero exit_code $?
  shifu_assert_string_contains error_message "$actual" \
    "Required option, -i/--item, is not set for the list-optr command"
}

shifu_test_list_optr_bad_var_cmd() {
  shifu_cmd_name list-optr-bad-var
  shifu_cmd_func no_op
  shifu_cmd_optr -i --item -- 1BAD... "bad var name"
}

test_shifu_run_optr_list_bad_var() {
  expected="Validation error (1):
* shifu_test_list_optr_bad_var_cmd: invalid variable name '1BAD'"
  actual=$(shifu_run shifu_test_list_optr_bad_var_cmd --shifu-validate 2>&1)
  shifu_assert_non_zero exit_code $?
  shifu_assert_strings_equal error_message "$expected" "$actual"
}

shifu_test_defer_list_cmd() {
  shifu_cmd_name defer-list
  shifu_cmd_subs shifu_test_scoped_list_leaf_cmd

  shifu_cmd_optd :defer: -l --list -- PARENT_LIST... "" "a deferred repeatable option"
}

shifu_test_eager_list_cmd() {
  shifu_cmd_name eager-list
  shifu_cmd_subs shifu_test_scoped_list_leaf_cmd

  shifu_cmd_optd :eager: -l --list -- PARENT_LIST... "" "an eager repeatable option"
}

shifu_test_defer_optr_list_cmd() {
  shifu_cmd_name defer-optr-list
  shifu_cmd_subs shifu_test_scoped_list_leaf_cmd

  shifu_cmd_optr :defer: -l --list -- PARENT_LIST... "a deferred required repeatable option"
}

shifu_test_eager_optr_list_cmd() {
  shifu_cmd_name eager-optr-list
  shifu_cmd_subs shifu_test_scoped_list_leaf_cmd

  shifu_cmd_optr :eager: -l --list -- PARENT_LIST... "an eager required repeatable option"
}

shifu_test_scoped_list_leaf_cmd() {
  shifu_cmd_name leaf
  shifu_cmd_func shifu_test_scoped_list_func
}

shifu_test_scoped_list_func() {
  result=""
  while shifu_itr_list PARENT_LIST; do
    result="$result$PARENT_LIST,"
  done
  echo "$result"
}

test_shifu_run_scoped_repeatable_option() {
  run_test() {
    shifu_test_params cmd @cmd_args expected -- "$@"
    actual=$(shifu_run $cmd $cmd_args 2>&1)
    shifu_assert_zero exit_code $?
    shifu_assert_strings_equal output "$expected" "$actual"
  }
  shifu_parameterize_test run_test \
  -- defer_space       shifu_test_defer_list_cmd       "leaf -l one -l two"  "one,two," \
  -- defer_attch       shifu_test_defer_list_cmd       "leaf -lone -ltwo"    "one,two," \
  -- defer_eq          shifu_test_defer_list_cmd       "leaf -l=one -l=two"  "one,two," \
  -- eager_space       shifu_test_eager_list_cmd       "-l one -l two leaf"  "one,two," \
  -- eager_attch       shifu_test_eager_list_cmd       "-lone -ltwo leaf"    "one,two," \
  -- eager_eq          shifu_test_eager_list_cmd       "-l=one -l=two leaf"  "one,two," \
  -- optr_defer_space  shifu_test_defer_optr_list_cmd  "leaf -l one -l two"  "one,two," \
  -- optr_defer_attch  shifu_test_defer_optr_list_cmd  "leaf -lone -ltwo"    "one,two," \
  -- optr_defer_eq     shifu_test_defer_optr_list_cmd  "leaf -l=one -l=two"  "one,two," \
  -- optr_eager_space  shifu_test_eager_optr_list_cmd  "-l one -l two leaf"  "one,two," \
  -- optr_eager_attch  shifu_test_eager_optr_list_cmd  "-lone -ltwo leaf"    "one,two," \
  -- optr_eager_eq     shifu_test_eager_optr_list_cmd  "-l=one -l=two leaf"  "one,two,"
}

test_shifu_run_optr_list_required_errors() {
  run_test() {
    shifu_test_params cmd @cmd_args expected_error -- "$@"
    actual=$(shifu_run $cmd $cmd_args 2>&1)
    shifu_assert_non_zero exit_code $?
    shifu_assert_string_contains error_message "$actual" "$expected_error"
  }
  shifu_parameterize_test run_test \
  -- leaf_missing   shifu_test_list_optr_cmd        ""     "Required option, -i/--item, is not set for the list-optr command" \
  -- defer_missing  shifu_test_defer_optr_list_cmd  "leaf" "Required option, -l/--list, is not set for the leaf command" \
  -- eager_missing  shifu_test_eager_optr_list_cmd  "leaf" "Required option, -l/--list, is not set for the eager-optr-list command"
}

shifu_test_bundle_cmd() {
  shifu_cmd_name bundle
  shifu_cmd_func shifu_test_bundle_func
  shifu_cmd_optb -a -- BIN_ONE false true "first binary"
  shifu_cmd_optb -b -- BIN_TWO false true "second binary"
  shifu_cmd_optb -c -- BIN_THREE false true "third binary"
  shifu_cmd_optb -readonly -- READONLY false true "multi-char single dash"
  shifu_cmd_optd -o --output -- VALUE_OPT none "value option"
  shifu_cmd_optd -l --list -- LIST_OPT... "" "list option"
  shifu_cmd_opto -p -- LIT_OPT    none always   "literal opto"
  shifu_cmd_opto -g -- GREEDY_OPT none :greedy: "greedy opto"
  shifu_cmd_opto -s -- STRICT_OPT none :strict: "strict opto"
  shifu_cmd_argr POS_ONE "positional"
  shifu_cmd_vale one two three
  shifu_cmd_args "remaining"
}

shifu_test_bundle_func() {
  bundle_result="$BIN_ONE $BIN_TWO $BIN_THREE $VALUE_OPT $READONLY $LIT_OPT $GREEDY_OPT $STRICT_OPT $POS_ONE"
}

test_shifu_run_bundle() {
  run_test() {
    shifu_test_params @args expected_result expected_parsed -- "$@"
    shifu_run shifu_test_bundle_cmd $args
    shifu_assert_zero exit_code $?
    shifu_assert_equal result "$bundle_result" "$expected_result"
    shifu_assert_equal parsed "$_shifu_args_parsed" "$expected_parsed"
  }
  shifu_parameterize_test run_test \
  -- bundle_two            "-ab one"         "true true false none false none none none one"    2 \
  -- bundle_three          "-abc one"        "true true true none false none none none one"     2 \
  -- value_ends            "-abo auto one"   "true true false auto false none none none one"    3 \
  -- exact_multi           "-readonly one"   "false false false none true none none none one"   2 \
  -- after_positional      "one -ab"         "true true false none false none none none one"    2 \
  -- after_remaining       "one r1 -ab"      "true true false none false none none none one"    2 \
  -- attached              "-oauto one"      "false false false auto false none none none one"  2 \
  -- attached_tail         "-aboauto one"    "true true false auto false none none none one"    2 \
  -- attached_mid          "-aob one"        "true false false b false none none none one"      2 \
  -- attached_eq           "-o=auto one"     "false false false auto false none none none one"  2 \
  -- value_ends_eq         "-abo=auto one"   "true true false auto false none none none one"    2 \
  -- opto_lit_bare         "-abp one"        "true true false none false always none none one"  2 \
  -- opto_lit_equals       "-abp=never one"  "true true false none false never none none one"   2 \
  -- opto_lit_continue     "-abpc one"       "true true true none false always none none one"   2 \
  -- opto_lit_first        "-pab one"        "true true false none false always none none one"  2 \
  -- opto_lit_reparse      "-abpoauto one"   "true true false auto false always none none one"  2 \
  -- opto_greedy_next      "-abg auto one"   "true true false none false none auto none one"    3 \
  -- opto_greedy_attached  "-abgauto one"    "true true false none false none auto none one"    2 \
  -- opto_greedy_equals    "-abg=never one"  "true true false none false none never none one"   2 \
  -- opto_greedy_bare      "-abg -c one"     "true true true none false none none none one"     3 \
  -- opto_strict_equals    "-abs=never one"  "true true false none false none none never one"   2 \
  -- opto_strict_next      "-abs two"        "true true false none false none none none two"    2 \
  -- opto_strict_continue  "-absc one"       "true true true none false none none none one"     2 \
  -- opto_strict_first     "-sab one"        "true true false none false none none none one"    2
}

test_shifu_run_bundle_help() {
  run_test() {
    shifu_test_params @args -- "$@"
    actual=$(shifu_run shifu_test_all_options_cmd $args 2>&1)
    shifu_assert_zero exit_code $?
    shifu_assert_string_contains help "$actual" "Usage"
  }
  shifu_parameterize_test run_test \
  -- help_last  "-fh" \
  -- help_first "-hf"
}

test_shifu_run_bundle_errors() {
  run_test() {
    shifu_test_params @args expected_error -- "$@"
    actual=$(shifu_run shifu_test_all_options_cmd $args 2>&1)
    shifu_assert_non_zero exit_code $?
    shifu_assert_string_contains error "$actual" "$expected_error"
  }
  shifu_parameterize_test run_test \
  -- unknown_head "-xy" "Invalid option: -xy" \
  -- unknown_tail "-fx" "Invalid option: -x"
}

test_shifu_run_eager_bundle() {
  run_test() {
    shifu_test_params @args expected -- "$@"
    shifu_run shifu_test_eager_root_cmd $args
    shifu_assert_zero exit_code $?
    shifu_assert_equal result "$BIN_OPT $ALT_OPT $DEF_OPT" "$expected"
  }
  shifu_parameterize_test run_test \
  -- two_binaries "sub-multi-eager -bc leaf-three"         "true true default" \
  -- value_ends   "sub-multi-eager -bcd data_one leaf-three" "true true data_one" \
  -- separate     "sub-multi-eager -b -c leaf-three"       "true true default"
}

test_shifu_run_eager_bundle_dispatch() {
  shifu_run shifu_test_eager_root_cmd sub-multi-eager -bc leaf-four one two three
  shifu_assert_zero exit_code $?
  shifu_assert_equal bin_opt "$BIN_OPT" true
  shifu_assert_equal alt_opt "$ALT_OPT" true
  shifu_assert_equal positional "$POSITIONAL_ARG" one
  shifu_assert_equal remaining "$leaf_four_args" "[two] [three]"
}

test_shifu_run_defer_bundle() {
  shifu_run shifu_test_root_cmd sub-two leaf-three -gG defer_one one two
  shifu_assert_zero exit_code $?
  shifu_assert_equal defer_bin "$DEFER_BIN" true
  shifu_assert_equal defer_def "$DEFER_DEF" defer_one
  shifu_assert_equal leaf_three_args "$leaf_three_args" "[one] [two]"
}

test_shifu_opt_build_env() {
  run_test() {
    shifu_test_params @decl exp_names exp_count -- "$@"
    _shifu_opt_build shifu_out '' ' ' $decl
    shifu_assert_strings_equal names "$exp_names" "$shifu_opt_env"
    shifu_assert_equal count "$exp_count" "$shifu_opt_count"
  }
  shifu_parameterize_test run_test \
  -- none   "-H --host -- VAR default help"       ""         3  \
  -- one    "-H --host =FOO -- VAR default help"  "FOO"      4  \
  -- first  "=FOO -H --host -- VAR default help"  "FOO"      4  \
  -- chain  "-t =FOO =BAR -- VAR default help"    "FOO BAR"  4  \
  -- mixed  "=FOO -t =BAR -- VAR default help"    "FOO BAR"  4
}

shifu_test_env_no_flag_cmd() {
  shifu_cmd_name env-no-flag
  shifu_cmd_func no_op
  shifu_cmd_optd =ONLYENV -- X default_x "env only, no flag"
}

test_shifu_env_no_flag_errors() {
  expected='Validation error (1):
* shifu_test_env_no_flag_cmd: option requires at least one flag'
  actual=$(shifu_run shifu_test_env_no_flag_cmd --shifu-validate 2>&1)
  shifu_assert_non_zero exit_code $?
  shifu_assert_strings_equal error "$expected" "$actual"
}

shifu_test_env_optd_cmd() {
  shifu_cmd_name env-optd
  shifu_cmd_func no_op
  shifu_cmd_optd --opt1 =TEST_OPT1 -- VAL1 default_val1 "opt1"
  shifu_cmd_optd --opt2 =TEST_OPT2 -- VAL2 default_val2 "opt2"
}

shifu_test_env_opto_cmd() {
  shifu_cmd_name env-opto
  shifu_cmd_func no_op
  shifu_cmd_opto -c --color =TEST_COLOR -- VAL1 auto always "color"
}

test_shifu_env_resolution_order() {
  run_test() {
    shifu_test_params cmd env_spec @args expected -- "$@"
    [ -n "$env_spec" ] && eval "export $env_spec"
    shifu_run "$cmd" $args
    shifu_assert_zero exit_code $?
    shifu_assert_equal value "$VAL1" "$expected"
  }
  shifu_parameterize_test run_test \
  -- optd_default  shifu_test_env_optd_cmd  ""                  ""              default_val1  \
  -- optd_env      shifu_test_env_optd_cmd  "TEST_OPT1=env"     ""              env           \
  -- optd_flag     shifu_test_env_optd_cmd  "TEST_OPT1=env"     "--opt1 flag"   flag          \
  -- optd_empty    shifu_test_env_optd_cmd  "TEST_OPT1="        ""              ""            \
  -- opto_default  shifu_test_env_opto_cmd  ""                  ""              auto          \
  -- opto_env      shifu_test_env_opto_cmd  "TEST_COLOR=never"  ""              never         \
  -- opto_bare     shifu_test_env_opto_cmd  "TEST_COLOR=never"  "--color"       always        \
  -- opto_value    shifu_test_env_opto_cmd  "TEST_COLOR=never"  "--color=red"   red
}

test_shifu_env_multi_option_independence() {
  run_test() {
    shifu_test_params env_spec exp1 exp2 -- "$@"
    [ -n "$env_spec" ] && eval "export $env_spec"
    shifu_run shifu_test_env_optd_cmd
    shifu_assert_zero exit_code $?
    shifu_assert_equal val1 "$VAL1" "$exp1"
    shifu_assert_equal val2 "$VAL2" "$exp2"
  }
  shifu_parameterize_test run_test \
  -- neither  ""                 default_val1  default_val2  \
  -- opt1     "TEST_OPT1=from1"  from1         default_val2  \
  -- opt2     "TEST_OPT2=from2"  default_val1  from2
}

shifu_test_env_optr_cmd() {
  shifu_cmd_name env-optr
  shifu_cmd_func no_op
  shifu_cmd_optr -t --token =TEST_TOKEN -- TOKEN "token option"
}

test_shifu_env_optr_satisfied_by_env() {
  export TEST_TOKEN=env_token
  shifu_run shifu_test_env_optr_cmd
  shifu_assert_zero exit_code $?
  shifu_assert_equal token "$TOKEN" env_token
}

test_shifu_env_optr_flag_beats_env() {
  export TEST_TOKEN=env_token
  shifu_run shifu_test_env_optr_cmd --token flag_token
  shifu_assert_zero exit_code $?
  shifu_assert_equal token "$TOKEN" flag_token
}

test_shifu_env_optr_missing_errors() {
  actual=$(shifu_run shifu_test_env_optr_cmd 2>&1)
  shifu_assert_non_zero exit_code $?
  shifu_assert_string_contains error "$actual" \
    "Required option, -t/--token, is not set for the env-optr command"
}

shifu_test_env_list_cmd() {
  shifu_cmd_name env-list
  shifu_cmd_func no_op
  shifu_cmd_optd -l --list =TEST_LIST -- LIST... "" "list plus env"
}

shifu_test_env_optr_list_cmd() {
  shifu_cmd_name env-optr-list
  shifu_cmd_func no_op
  shifu_cmd_optr -l --list =TEST_LIST -- LIST... "required list plus env"
}

test_shifu_env_list_combo_errors() {
  run_test() {
    shifu_test_params cmd -- "$@"
    expected="Validation error (1):
* $cmd: cannot combine repeatable (...) with env-var fallback 'LIST'"
    actual=$(shifu_run $cmd --shifu-validate 2>&1)
    shifu_assert_non_zero exit_code $?
    shifu_assert_strings_equal error "$expected" "$actual"
  }
  shifu_parameterize_test run_test \
  -- optd shifu_test_env_list_cmd \
  -- optr shifu_test_env_optr_list_cmd
}

shifu_test_env_chain_cmd() {
  shifu_cmd_name env-chain
  shifu_cmd_func no_op
  shifu_cmd_optd -t --token =TEST_A =TEST_B -- TOKEN default_token "token"
}

test_shifu_env_chain_first_set_wins() {
  export TEST_B=from_b
  shifu_run shifu_test_env_chain_cmd
  shifu_assert_zero exit_code $?
  shifu_assert_equal token "$TOKEN" from_b
}

test_shifu_env_chain_empty_first_beats_set_second() {
  export TEST_A=""
  export TEST_B=from_b
  shifu_run shifu_test_env_chain_cmd
  shifu_assert_zero exit_code $?
  shifu_assert_equal token "$TOKEN" ""
}

shifu_test_env_help_cmd() {
  shifu_cmd_name env-help
  shifu_cmd_subs shifu_test_env_help_leaf_cmd
  shifu_cmd_optd :defer: -G --global-host =GLOBAL_HOST -- GLOBAL_HOST gh.example "Deferred host"
}

shifu_test_env_help_leaf_cmd() {
  shifu_cmd_name leaf
  shifu_cmd_func no_op
  shifu_cmd_optd -H --host =GH_HOST -- HOST github.com "GitHub host"
  shifu_cmd_optr -t --token =TOKEN =GH_TOKEN -- TOKEN "Auth token"
  shifu_cmd_opto -c --color =COLORIZE -- COLOR auto always "Colorize output"
  shifu_cmd_argr TARGET "target positional"
  shifu_cmd_vale one two
}

test_shifu_env_help() {
  actual=$(shifu_run shifu_test_env_help_cmd leaf --help 2>&1)
  shifu_assert_string_contains help_defer "$actual" 'Deferred host
    Env Var: GLOBAL_HOST
    Default: gh.example'
  shifu_assert_string_contains help_optd "$actual" 'GitHub host
    Env Var: GH_HOST
    Default: github.com'
  shifu_assert_string_contains help_optr "$actual" 'Auth token
    Required
    Env Var: TOKEN, GH_TOKEN'
  shifu_assert_string_contains help_opto "$actual" 'Colorize output
    Env Var: COLORIZE
    Default: auto'
  shifu_assert_string_contains help_argr "$actual" 'target positional
    Allowed: one, two'
}

test_shifu_env_comp_names_exclude_env() {
  shifu_comp_option_names=""
  shifu_cmd=shifu_test_env_help_leaf_cmd
  shifu_current_word="-"
  _shifu_complete_option_names
  shifu_assert_strings_equal collected "-H --host -t --token -c --color -h --help" "$shifu_comp_option_names"
}

test_shifu_env_comp_value_after_env_option() {
  expected="one two"
  actual=$(_shifu_complete shifu_test_env_help_leaf_cmd --shifu-complete cur_word -H alpha)
  shifu_assert_strings_equal completion "$expected" "$actual"
}

shifu_test_env_bad_name_cmd() {
  shifu_cmd_name env-bad-name
  shifu_cmd_func no_op
  shifu_cmd_optd -x =1BAD -- X default_x "bad env name"
}

test_shifu_env_invalid_name_errors() {
  actual=$(shifu_run shifu_test_env_bad_name_cmd --shifu-validate 2>&1)
  shifu_assert_non_zero exit_code $?
  shifu_assert_string_contains error "$actual" "shifu_test_env_bad_name_cmd: invalid environment variable name '=1BAD'"
}

shifu_test_help_empty_default_cmd() {
  shifu_cmd_name empty-default
  shifu_cmd_subs shifu_test_help_empty_default_leaf_cmd
  shifu_cmd_optd :defer: -D --defer-optd -- DEFER_OPTD "" "Deferred empty optd"
  shifu_cmd_opto :defer: -O --defer-opto -- DEFER_OPTO "" :strict: "Deferred empty opto"
}

shifu_test_help_empty_default_leaf_cmd() {
  shifu_cmd_name leaf
  shifu_cmd_func no_op
  shifu_cmd_optd -d --optd -- OPTD "" "Empty optd"
  shifu_cmd_optd -e --optd-env =MY_VAR -- OPTD_ENV "" "Empty optd with env"
  shifu_cmd_opto -o --opto -- OPTO "" always "Empty opto"
}

test_shifu_help_empty_default() {
  expected='Options
  -d, --optd [OPTD]
    Empty optd
  -e, --optd-env [OPTD_ENV]
    Empty optd with env
    Env Var: MY_VAR
  -o, --opto [OPTO]
    Empty opto
  -D, --defer-optd [DEFER_OPTD]
    Deferred empty optd
  -O, --defer-opto [DEFER_OPTO]
    Deferred empty opto
  -h, --help
    Show this help'
  actual=$(shifu_run shifu_test_help_empty_default_cmd leaf --help 2>&1)
  shifu_assert_strings_equal help_message "$expected" "$actual"
}

# Validation tests
shifu_test_validate_missing_name_cmd() {
  shifu_cmd_func no_op
}

shifu_test_validate_missing_target_cmd() {
  shifu_cmd_name no-target
}

shifu_test_validate_both_targets_cmd() {
  shifu_cmd_name both-targets
  shifu_cmd_subs no_op_cmd
  shifu_cmd_func no_op
}

shifu_test_validate_parent_with_bad_sub_cmd() {
  shifu_cmd_name bad-parent
  shifu_cmd_subs no_op_cmd shifu_test_validate_missing_name_cmd
}

shifu_test_validate_dup_sub_a_cmd() {
  shifu_cmd_name dup
  shifu_cmd_func no_op
}

shifu_test_validate_dup_sub_b_cmd() {
  shifu_cmd_name dup
  shifu_cmd_func no_op
}

shifu_test_validate_dup_subs_cmd() {
  shifu_cmd_name dup-parent
  shifu_cmd_subs shifu_test_validate_dup_sub_a_cmd shifu_test_validate_dup_sub_b_cmd
}

shifu_test_validate_missing_sub_cmd() {
  shifu_cmd_name missing-sub
  shifu_cmd_subs shifu_test_validate_nope_cmd
}

shifu_test_validate_missing_func_cmd() {
  shifu_cmd_name missing-func
  shifu_cmd_func shifu_test_validate_nope_func
}

shifu_test_validate_bad_flag_cmd() {
  shifu_cmd_name bad-flag
  shifu_cmd_func no_op
  shifu_cmd_optd flag -- VAR default "bad flag"
}

shifu_test_validate_bad_env_cmd() {
  shifu_cmd_name bad-env
  shifu_cmd_func no_op
  shifu_cmd_optd -f =1BAD -- VAR default "bad env"
}

shifu_test_validate_bad_var_cmd() {
  shifu_cmd_name bad-var
  shifu_cmd_func no_op
  shifu_cmd_optd -f -- 1BAD default "bad var"
}

shifu_test_validate_nonleaf_no_scope_cmd() {
  shifu_cmd_name no-scope
  shifu_cmd_subs no_op_cmd
  shifu_cmd_optd -f -- VAR default "missing scope"
}

shifu_test_validate_nonleaf_positional_cmd() {
  shifu_cmd_name nonleaf-positional
  shifu_cmd_subs no_op_cmd
  shifu_cmd_argr ARG "positional on non-leaf"
}

shifu_test_validate_bad_arg_order_cmd() {
  shifu_cmd_name bad-order
  shifu_cmd_func no_op
  shifu_cmd_argr ARG "positional"
  shifu_cmd_optd -f -- VAR default "option after positional"
}

shifu_test_validate_list_env_cmd() {
  shifu_cmd_name list-env
  shifu_cmd_func no_op
  shifu_cmd_optd -f =MY_ENV -- LIST... "" "list with env"
}

shifu_test_validate_duplicate_comp_cmd() {
  shifu_cmd_name duplicate-comp
  shifu_cmd_func no_op
  shifu_cmd_optd -f -- VAR default "duplicate comp"
  shifu_cmd_vale a b
  shifu_cmd_vale c d
}

shifu_test_validate_missing_valf_cmd() {
  shifu_cmd_name missing-valf
  shifu_cmd_func no_op
  shifu_cmd_optd -f -- VAR default "missing valf"
  shifu_cmd_valf shifu_test_validate_nope_valf
}

shifu_test_validate_space_name_cmd() {
  shifu_cmd_name bad name
  shifu_cmd_func no_op
}

shifu_test_validate_multiple_errors_cmd() {
  shifu_cmd_name multi-bad
  shifu_cmd_subs shifu_test_validate_missing_name_cmd shifu_test_validate_bad_flag_cmd shifu_test_validate_nope_cmd
}

test_shifu_validate_good() {
  run_test() {
    shifu_test_params cmd -- "$@"
    actual=$(shifu_run "$cmd" --shifu-validate 2>&1)
    shifu_assert_zero exit_code $?
    shifu_assert_empty output "$actual"
  }
  shifu_parameterize_test run_test \
  -- leaf shifu_test_leaf_one_cmd \
  -- tree shifu_test_root_cmd
}

test_shifu_validate_bad() {
  run_test() {
    shifu_test_params cmd expected_error -- "$@"
    actual=$(shifu_run "$cmd" --shifu-validate 2>&1)
    shifu_assert_non_zero exit_code $?
    shifu_assert_string_contains error_message "$actual" "$expected_error"
  }
  shifu_parameterize_test run_test \
  -- missing_name shifu_test_validate_missing_name_cmd \
       "shifu_test_validate_missing_name_cmd: missing shifu_cmd_name" \
  -- missing_subs_and_func shifu_test_validate_missing_target_cmd \
       "shifu_test_validate_missing_target_cmd: must set exactly one of shifu_cmd_subs or shifu_cmd_func" \
  -- both_subs_and_func shifu_test_validate_both_targets_cmd \
       "shifu_test_validate_both_targets_cmd: must set exactly one of shifu_cmd_subs or shifu_cmd_func" \
  -- bad_subcmd shifu_test_validate_parent_with_bad_sub_cmd \
       "shifu_test_validate_missing_name_cmd: missing shifu_cmd_name" \
  -- duplicate_subcmd shifu_test_validate_dup_subs_cmd \
       "shifu_test_validate_dup_subs_cmd: has duplicate subcommand name 'dup'" \
  -- undefined_root shifu_test_validate_nope_cmd \
       "shifu_test_validate_nope_cmd: is undefined" \
  -- undefined_subcmd shifu_test_validate_missing_sub_cmd \
       "shifu_test_validate_missing_sub_cmd: references undefined subcommand 'shifu_test_validate_nope_cmd'" \
  -- undefined_func shifu_test_validate_missing_func_cmd \
       "shifu_test_validate_missing_func_cmd: references undefined function 'shifu_test_validate_nope_func'" \
  -- bad_flag shifu_test_validate_bad_flag_cmd \
       "shifu_test_validate_bad_flag_cmd: option flags must start with - or --, got 'flag'" \
  -- bad_env shifu_test_validate_bad_env_cmd \
       "shifu_test_validate_bad_env_cmd: invalid environment variable name '=1BAD'" \
  -- bad_var shifu_test_validate_bad_var_cmd \
       "shifu_test_validate_bad_var_cmd: invalid variable name '1BAD'" \
  -- nonleaf_no_scope shifu_test_validate_nonleaf_no_scope_cmd \
       "shifu_test_validate_nonleaf_no_scope_cmd: mode :eager: or :defer: required in non-leaf commands" \
  -- nonleaf_positional shifu_test_validate_nonleaf_positional_cmd \
       "shifu_test_validate_nonleaf_positional_cmd: positional arguments can only be used in leaf commands" \
  -- bad_arg_order shifu_test_validate_bad_arg_order_cmd \
       "shifu_test_validate_bad_arg_order_cmd: no options after positional/remaining arguments 'VAR'" \
  -- list_env shifu_test_validate_list_env_cmd \
       "shifu_test_validate_list_env_cmd: cannot combine repeatable (...) with env-var fallback 'LIST'" \
  -- duplicate_comp shifu_test_validate_duplicate_comp_cmd \
       "shifu_test_validate_duplicate_comp_cmd: can only add one value function per argument" \
  -- undefined_valf shifu_test_validate_missing_valf_cmd \
       "shifu_test_validate_missing_valf_cmd: undefined value function 'shifu_test_validate_nope_valf'" \
  -- space_in_name shifu_test_validate_space_name_cmd \
       "shifu_test_validate_space_name_cmd: shifu_cmd_name cannot contain spaces, got 'bad name'"
}

test_shifu_validate_error_goes_to_stderr() {
  stdout=$(shifu_run shifu_test_validate_missing_name_cmd --shifu-validate 2>/dev/null)
  shifu_assert_non_zero exit_code $?
  shifu_assert_empty stdout "$stdout"
}

test_shifu_validate_multiple_errors() {
  expected="Validation errors (3):
* shifu_test_validate_multiple_errors_cmd: references undefined subcommand 'shifu_test_validate_nope_cmd'
* shifu_test_validate_missing_name_cmd: missing shifu_cmd_name
* shifu_test_validate_bad_flag_cmd: option flags must start with - or --, got 'flag'"
  actual=$(shifu_run shifu_test_validate_multiple_errors_cmd --shifu-validate 2>&1)
  shifu_assert_non_zero exit_code $?
  shifu_assert_strings_equal error_message "$expected" "$actual"
}

shifu_test_bundle_delim_cmd() {
  shifu_cmd_name bundle-delim
  shifu_cmd_func shifu_test_bundle_func
  shifu_cmd_optb -a -- BIN_ONE false true "first binary"
  shifu_cmd_optb -b -- BIN_TWO false true "second binary"
  shifu_cmd_optb -c -- BIN_THREE false true "third binary"
  shifu_cmd_optb -readonly -- READONLY false true "multi-char single dash"
  shifu_cmd_optd -o --output -- VALUE_OPT none "value option"
  shifu_cmd_optd -l --list -- LIST_OPT... "" "list option"
  shifu_cmd_opto -p -- LIT_OPT    none always   "literal opto"
  shifu_cmd_opto -g -- GREEDY_OPT none :greedy: "greedy opto"
  shifu_cmd_opto -s -- STRICT_OPT none :strict: "strict opto"
  shifu_cmd_argr POS_ONE "positional"
  shifu_cmd_args "remaining"
}

test_shifu_run_bundle_delimiter() {
  shifu_run shifu_test_bundle_delim_cmd -- -ab one
  shifu_assert_zero exit_code $?
  shifu_assert_equal result "$bundle_result" "false false false none false none none none -ab"
  shifu_assert_equal parsed "$_shifu_args_parsed" 2
}

shifu_test_vale_opts_cmd() {
  shifu_cmd_name vale-opts
  shifu_cmd_func shifu_test_vale_opts_func
  shifu_cmd_optd -e --env =ENV_VAL -- ENV bad_default "environment"
  shifu_cmd_vale dev staging prod
  shifu_cmd_optd -t --tag -- TAG... bad_default "tags"
  shifu_cmd_vale one two three
  shifu_cmd_opto -c --color =COLOR_ENV -- COLOR bad_default always "literal opto"
  shifu_cmd_vale auto always never
  shifu_cmd_opto -m --mode -- MODE bad_default :greedy: "greedy opto"
  shifu_cmd_vale fast slow
  shifu_cmd_opto -s --strict -- STRICT bad_default :strict: "strict opto"
  shifu_cmd_vale on off
  shifu_cmd_optr -r --role -- ROLE "required role"
  shifu_cmd_vale admin user
  shifu_cmd_optr -g --group -- GROUP... "required groups"
  shifu_cmd_vale core ops
  shifu_cmd_optd --phrase -- PHRASE none "value with space"
  shifu_cmd_vale "hello world" "foo bar"
  shifu_cmd_optd --plain -- PLAIN none "unvalidated option"
}

shifu_test_vale_opts_func() {
  vale_groups=""
  while shifu_itr_list GROUP; do
    vale_groups="${vale_groups:+$vale_groups,}$GROUP"
  done
  vale_tags=""
  while shifu_itr_list TAG; do
    vale_tags="${vale_tags:+$vale_tags,}$TAG"
  done
  vale_result="$ENV|$vale_tags|$COLOR|$MODE|$STRICT|$ROLE|$vale_groups|$PHRASE|$PLAIN"
}

test_shifu_vale_opts_valid() {
  run_test() {
    shifu_test_params @args expected -- "$@"
    shifu_run shifu_test_vale_opts_cmd $args
    shifu_assert_zero exit_code $?
    shifu_assert_strings_equal result "$expected" "$vale_result"
  }
  shifu_parameterize_test run_test \
  -- defaults_and_bare "-r admin -g core -c -m -s" \
       "bad_default|bad_default|always|bad_default|bad_default|admin|core|none|none" \
  -- explicit_valid    "-e prod -t one -t two -c=never -m fast -s=on -r user -g core -g ops --plain anything" \
       "prod|bad_default,one,two|never|fast|on|user|core,ops|none|anything" \
  -- equals_form       "--env=staging --role=admin --group=ops --tag=three --mode=slow" \
       "staging|bad_default,three|bad_default|slow|bad_default|admin|ops|none|none"
}

test_shifu_vale_space_value() {
  shifu_run shifu_test_vale_opts_cmd -r admin -g core --phrase "hello world"
  shifu_assert_zero exit_code $?
  shifu_assert_strings_equal phrase "hello world" "$PHRASE"

  stderr=$(shifu_run shifu_test_vale_opts_cmd -r admin -g core --phrase hello 2>&1 >/dev/null)
  shifu_assert_non_zero exit_code $?
  shifu_assert_strings_equal stderr "Invalid --phrase value: 'hello' (allowed: hello world, foo bar)" "$stderr"
}

test_shifu_vale_opts_invalid() {
  run_test() {
    shifu_test_params @args expected_err -- "$@"
    stdout=$(shifu_run shifu_test_vale_opts_cmd $args 2>/dev/null)
    shifu_assert_non_zero exit_code $?
    shifu_assert_empty stdout "$stdout"
    stderr=$(shifu_run shifu_test_vale_opts_cmd $args 2>&1 >/dev/null)
    shifu_assert_non_zero exit_code $?
    shifu_assert_strings_equal stderr "$expected_err" "$stderr"
  }
  shifu_parameterize_test run_test \
  -- optd_space     "-r admin -g core -e local" \
       "Invalid -e/--env value: 'local' (allowed: dev, staging, prod)" \
  -- optd_eq        "-r admin -g core --env=local" \
       "Invalid -e/--env value: 'local' (allowed: dev, staging, prod)" \
  -- optd_empty     "-r admin -g core --env=" \
       "Invalid -e/--env value: '' (allowed: dev, staging, prod)" \
  -- optd_list_2nd  "-r admin -g core -t one -t four" \
       "Invalid -t/--tag value: 'four' (allowed: one, two, three)" \
  -- opto_lit_eq    "-r admin -g core -c=blue" \
       "Invalid -c/--color value: 'blue' (allowed: auto, always, never)" \
  -- opto_greedy    "-r admin -g core -m turbo" \
       "Invalid -m/--mode value: 'turbo' (allowed: fast, slow)" \
  -- opto_strict_eq "-r admin -g core -s=maybe" \
       "Invalid -s/--strict value: 'maybe' (allowed: on, off)" \
  -- optr_single    "-r guest -g core" \
       "Invalid -r/--role value: 'guest' (allowed: admin, user)" \
  -- optr_list      "-r admin -g dev" \
       "Invalid -g/--group value: 'dev' (allowed: core, ops)"
}

shifu_test_vale_pos_cmd() {
  shifu_cmd_name vale-pos
  shifu_cmd_func shifu_test_vale_pos_func
  shifu_cmd_argr ACTION "action"
  shifu_cmd_vale start stop restart
  shifu_cmd_argr TARGET "target"
  shifu_cmd_vale api web
  shifu_cmd_args "extras"
  shifu_cmd_vale dry-run verbose
}

shifu_test_vale_pos_func() {
  vale_pos_result="$ACTION|$TARGET|$(shifu_test_format_args "$@")"
}

shifu_test_vale_rem_only_cmd() {
  shifu_cmd_name vale-rem
  shifu_cmd_func shifu_test_vale_rem_only_func
  shifu_cmd_args "items"
  shifu_cmd_vale a b c
}

shifu_test_vale_rem_only_func() {
  vale_rem_result="$(shifu_test_format_args "$@")"
}

test_shifu_vale_positional_and_remaining() {
  shifu_run shifu_test_vale_pos_cmd start api dry-run verbose
  shifu_assert_zero exit_code $?
  shifu_assert_strings_equal result "start|api|[dry-run] [verbose]" "$vale_pos_result"

  shifu_run shifu_test_vale_rem_only_cmd a c
  shifu_assert_zero exit_code $?
  shifu_assert_strings_equal result "[a] [c]" "$vale_rem_result"

  run_test() {
    shifu_test_params cmd @args expected_err -- "$@"
    stdout=$(shifu_run "$cmd" $args 2>/dev/null)
    shifu_assert_non_zero exit_code $?
    shifu_assert_empty stdout "$stdout"
    stderr=$(shifu_run "$cmd" $args 2>&1 >/dev/null)
    shifu_assert_non_zero exit_code $?
    shifu_assert_strings_equal stderr "$expected_err" "$stderr"
  }
  shifu_parameterize_test run_test \
  -- bad_pos_1    shifu_test_vale_pos_cmd      "deploy api"       "Invalid ACTION value: 'deploy' (allowed: start, stop, restart)" \
  -- bad_pos_2    shifu_test_vale_pos_cmd      "start db"         "Invalid TARGET value: 'db' (allowed: api, web)" \
  -- bad_rem      shifu_test_vale_pos_cmd      "start api quiet"  "Invalid REMAINING value: 'quiet' (allowed: dry-run, verbose)" \
  -- bad_rem_only shifu_test_vale_rem_only_cmd "a z"              "Invalid REMAINING value: 'z' (allowed: a, b, c)"
}

shifu_test_valf_envs() {
  printf '%s\n' dev "" staging prod
}

shifu_test_valf_tags() {
  [ -n "${shifu_valf_trace:-}" ] && printf 'valf_called\n' >&2
  printf '%s\n' one two three
}

shifu_test_valf_phrases() {
  printf 'hello world\nfoo bar'
}

shifu_test_valf_empty() {
  printf '\n\n'
}

shifu_test_valf_colors() {
  printf '%s\n' auto always never
}

shifu_test_valf_modes() {
  printf '%s\n' fast slow
}

shifu_test_valf_roles() {
  printf '%s\n' admin user
}

shifu_test_valf_pos() {
  printf '%s\n' start stop restart
}

shifu_test_valf_rem() {
  printf '%s\n' dry-run verbose
}

shifu_test_valf_opts_cmd() {
  shifu_cmd_name valf-opts
  shifu_cmd_func shifu_test_valf_opts_func
  shifu_cmd_optd -e --env -- ENV bad_default "environment"
  shifu_cmd_valf shifu_test_valf_envs
  shifu_cmd_optd -t --tag -- TAG... "" "tags"
  shifu_cmd_valf shifu_test_valf_tags
  shifu_cmd_opto -c --color -- COLOR bad_default always "literal opto"
  shifu_cmd_valf shifu_test_valf_colors
  shifu_cmd_opto -m --mode -- MODE bad_default :greedy: "greedy opto"
  shifu_cmd_valf shifu_test_valf_modes
  shifu_cmd_optr -r --role =ROLE_ENV =ROLE2_ENV -- ROLE "required role"
  shifu_cmd_valf shifu_test_valf_roles
  shifu_cmd_optd --phrase -- PHRASE none "value with space"
  shifu_cmd_valf shifu_test_valf_phrases
  shifu_cmd_optd --empty-fn -- EMPTY_FN none "empty allowed list"
  shifu_cmd_valf shifu_test_valf_empty
  shifu_cmd_argr ACTION "action"
  shifu_cmd_valf shifu_test_valf_pos
  shifu_cmd_args "extras"
  shifu_cmd_valf shifu_test_valf_rem
}

shifu_test_valf_opts_func() {
  valf_tags=""
  while shifu_itr_list TAG; do
    valf_tags="${valf_tags:+$valf_tags,}$TAG"
  done
  valf_result="$ENV|$valf_tags|$COLOR|$MODE|$ROLE|$PHRASE|$ACTION|$(shifu_test_format_args "$@")"
}

test_shifu_valf_valid() {
  shifu_run shifu_test_valf_opts_cmd -r admin -m -c start
  shifu_assert_zero exit_code $?
  shifu_assert_strings_equal defaults "bad_default||always|bad_default|admin|none|start|" "$valf_result"

  shifu_run shifu_test_valf_opts_cmd -e staging -t one -t two -c=never -m fast -r user --phrase "foo bar" stop dry-run verbose
  shifu_assert_zero exit_code $?
  shifu_assert_strings_equal explicit "staging|one,two|never|fast|user|foo bar|stop|[dry-run] [verbose]" "$valf_result"
}

test_shifu_valf_invalid() {
  run_test() {
    shifu_test_params @args expected_err -- "$@"
    stdout=$(shifu_run shifu_test_valf_opts_cmd $args 2>/dev/null)
    shifu_assert_non_zero exit_code $?
    shifu_assert_empty stdout "$stdout"
    stderr=$(shifu_run shifu_test_valf_opts_cmd $args 2>&1 >/dev/null)
    shifu_assert_non_zero exit_code $?
    shifu_assert_strings_equal stderr "$expected_err" "$stderr"
  }
  shifu_parameterize_test run_test \
  -- optd_empty_line_skipped "-r admin -e local start" \
       "Invalid -e/--env value: 'local' (allowed: dev, staging, prod)" \
  -- optd_blank_rejected     "-r admin --env= start" \
       "Invalid -e/--env value: '' (allowed: dev, staging, prod)" \
  -- optd_list_2nd           "-r admin -t one -t four start" \
       "Invalid -t/--tag value: 'four' (allowed: one, two, three)" \
  -- opto_lit_eq             "-r admin -c=blue start" \
       "Invalid -c/--color value: 'blue' (allowed: auto, always, never)" \
  -- opto_greedy             "-r admin -m turbo start" \
       "Invalid -m/--mode value: 'turbo' (allowed: fast, slow)" \
  -- optr                    "-r guest start" \
       "Invalid -r/--role value: 'guest' (allowed: admin, user)" \
  -- no_trailing_newline     "-r admin --phrase foo start" \
       "Invalid --phrase value: 'foo' (allowed: hello world, foo bar)" \
  -- empty_valf              "-r admin --empty-fn anything start" \
       "Invalid --empty-fn value: 'anything' (no allowed values)" \
  -- argr                    "-r admin deploy" \
       "Invalid ACTION value: 'deploy' (allowed: start, stop, restart)" \
  -- args                    "-r admin start quiet" \
       "Invalid REMAINING value: 'quiet' (allowed: dry-run, verbose)"
}

test_shifu_valf_cached() {
  shifu_valf_trace=1
  stderr=$(shifu_run shifu_test_valf_opts_cmd -r admin -t one -t two -t three start 2>&1 >/dev/null)
  shifu_assert_zero exit_code $?
  shifu_assert_strings_equal calls "valf_called" "$stderr"
}

test_shifu_val_defer_and_bundle() {
  valid=$(shifu_run shifu_test_root_cmd sub-one leaf-one -gG defer_one -S sub_defer_two >/dev/null && printf '%s|%s|%s' "$DEFER_BIN" "$DEFER_DEF" "$SUB_DEFER")
  shifu_assert_zero exit_code $?
  shifu_assert_strings_equal valid "true|defer_one|sub_defer_two" "$valid"

  attached=$(shifu_run shifu_test_root_cmd sub-one leaf-one -gGdefer_two -S=sub_defer_three >/dev/null && printf '%s|%s|%s' "$DEFER_BIN" "$DEFER_DEF" "$SUB_DEFER")
  shifu_assert_zero exit_code $?
  shifu_assert_strings_equal attached "true|defer_two|sub_defer_three" "$attached"

  run_test() {
    shifu_test_params cmd @args expected_err -- "$@"
    stdout=$(shifu_run "$cmd" $args 2>/dev/null)
    shifu_assert_non_zero exit_code $?
    shifu_assert_empty stdout "$stdout"
    stderr=$(shifu_run "$cmd" $args 2>&1 >/dev/null)
    shifu_assert_non_zero exit_code $?
    shifu_assert_strings_equal stderr "$expected_err" "$stderr"
  }
  shifu_parameterize_test run_test \
  -- defer_vale_space   shifu_test_root_cmd       "sub-one leaf-one -G local" \
       "Invalid -G/--defer-def value: 'local' (allowed: defer_one, defer_two, defer_three)" \
  -- defer_vale_eq      shifu_test_root_cmd       "sub-one leaf-one --defer-def=local" \
       "Invalid -G/--defer-def value: 'local' (allowed: defer_one, defer_two, defer_three)" \
  -- defer_vale_bundle  shifu_test_root_cmd       "sub-one leaf-one -gGlocal" \
       "Invalid -G/--defer-def value: 'local' (allowed: defer_one, defer_two, defer_three)" \
  -- defer_valf_space   shifu_test_root_cmd       "sub-one leaf-one -S four" \
       "Invalid -S/--sub-defer value: 'four' (allowed: sub_defer_one, sub_defer_two, sub_defer_three)" \
  -- defer_valf_eq      shifu_test_root_cmd       "sub-one leaf-one --sub-defer=four" \
       "Invalid -S/--sub-defer value: 'four' (allowed: sub_defer_one, sub_defer_two, sub_defer_three)" \
  -- eager_vale         shifu_test_root_cmd       "sub-two -e apac leaf-three" \
       "Invalid -e/--eager-test value: 'apac' (allowed: eager, option, test)" \
  -- attached_vale      shifu_test_vale_opts_cmd  "-r admin -g core -estage" \
       "Invalid -e/--env value: 'stage' (allowed: dev, staging, prod)" \
  -- attached_valf      shifu_test_valf_opts_cmd  "-rguest start" \
       "Invalid -r/--role value: 'guest' (allowed: admin, user)"
}

test_shifu_val_env_valid_and_override() {
  run_test() {
    shifu_test_params env_spec cmd @args var_expr expected -- "$@"
    actual=$(eval "$env_spec; export ${env_spec%%=*};" \
                  "shifu_run $cmd $args >/dev/null && printf '%s' \"$var_expr\"")
    shifu_assert_zero exit_code $?
    shifu_assert_strings_equal result "$expected" "$actual"
  }
  shifu_parameterize_test run_test \
  -- defer_vale_env       "DEFER_DEF_ENV=defer_two"      shifu_test_root_cmd \
       "sub-one leaf-one"                     '$DEFER_DEF'   "defer_two" \
  -- defer_valf_env       "SUB_DEFER_ENV=sub_defer_two"  shifu_test_root_cmd \
       "sub-one leaf-one"                     '$SUB_DEFER'   "sub_defer_two" \
  -- eager_vale_env       "EAGER_TEST_ENV=option"        shifu_test_root_cmd \
       "sub-two leaf-three one two"           '$EAGER_TEST'  "option" \
  -- leaf_optd_env        "ENV_VAL=prod"                 shifu_test_vale_opts_cmd \
       "-r admin -g core"                     '$ENV'         "prod" \
  -- leaf_opto_env        "COLOR_ENV=never"              shifu_test_vale_opts_cmd \
       "-r admin -g core"                     '$COLOR'       "never" \
  -- leaf_optr_env2       "ROLE2_ENV=user"               shifu_test_valf_opts_cmd \
       "start"                                '$ROLE'        "user" \
  -- defer_vale_override  "DEFER_DEF_ENV=bad"            shifu_test_root_cmd \
       "sub-one leaf-one -G defer_three"      '$DEFER_DEF'   "defer_three" \
  -- defer_valf_override  "SUB_DEFER_ENV=bad"            shifu_test_root_cmd \
       "sub-one leaf-one -S sub_defer_three"  '$SUB_DEFER'   "sub_defer_three" \
  -- eager_vale_override  "EAGER_TEST_ENV=bad"           shifu_test_root_cmd \
       "sub-two -e test leaf-three one two"   '$EAGER_TEST'  "test" \
  -- leaf_optd_override   "ENV_VAL=bad"                  shifu_test_vale_opts_cmd \
       "-r admin -g core -e staging"          '$ENV'         "staging" \
  -- leaf_opto_bare       "COLOR_ENV=bad"                shifu_test_vale_opts_cmd \
       "-r admin -g core -c"                  '$COLOR'       "always" \
  -- leaf_optr_override   "ROLE_ENV=bad"                 shifu_test_valf_opts_cmd \
       "-r admin start"                       '$ROLE'        "admin"
}

test_shifu_val_env_invalid() {
  run_test() {
    shifu_test_params env_assign cmd @args expected_err -- "$@"
    stdout=$(eval "$env_assign; export ${env_assign%%=*}; shifu_run $cmd $args" 2>/dev/null)
    shifu_assert_non_zero exit_code $?
    shifu_assert_empty stdout "$stdout"
    stderr=$(eval "$env_assign; export ${env_assign%%=*}; shifu_run $cmd $args" 2>&1 >/dev/null)
    shifu_assert_non_zero exit_code $?
    shifu_assert_strings_equal stderr "$expected_err" "$stderr"
  }
  shifu_parameterize_test run_test \
  -- root_defer_env  "DEFER_DEF_ENV=local"  shifu_test_root_cmd       "sub-one leaf-one" \
       "Invalid -G/--defer-def value: 'local' (allowed: defer_one, defer_two, defer_three)" \
  -- root_empty_env  "DEFER_DEF_ENV="       shifu_test_root_cmd       "sub-one leaf-one" \
       "Invalid -G/--defer-def value: '' (allowed: defer_one, defer_two, defer_three)" \
  -- sub_defer_valf  "SUB_DEFER_ENV=four"   shifu_test_root_cmd       "sub-one leaf-one" \
       "Invalid -S/--sub-defer value: 'four' (allowed: sub_defer_one, sub_defer_two, sub_defer_three)" \
  -- eager_env       "EAGER_TEST_ENV=apac"  shifu_test_root_cmd       "sub-two unknown" \
       "Invalid -e/--eager-test value: 'apac' (allowed: eager, option, test)" \
  -- leaf_optd_env   "ENV_VAL=local"        shifu_test_vale_opts_cmd  "-r admin -g core" \
       "Invalid -e/--env value: 'local' (allowed: dev, staging, prod)" \
  -- leaf_opto_env   "COLOR_ENV=blue"       shifu_test_vale_opts_cmd  "-r admin -g core" \
       "Invalid -c/--color value: 'blue' (allowed: auto, always, never)" \
  -- leaf_optr_env   "ROLE_ENV=guest"       shifu_test_valf_opts_cmd  "start" \
       "Invalid -r/--role value: 'guest' (allowed: admin, user)" \
  -- leaf_optr_env2  "ROLE2_ENV=guest"      shifu_test_valf_opts_cmd  "start" \
       "Invalid -r/--role value: 'guest' (allowed: admin, user)"
}

test_shifu_val_help() {
  shifu_valf_trace=1
  actual=$(shifu_run shifu_test_valf_opts_cmd --help 2>&1)
  shifu_assert_zero exit_code $?
  shifu_assert_string_not_contains valf_not_called "$actual" "valf_called"

  actual=$(shifu_run shifu_test_vale_pos_cmd --help 2>&1)
  shifu_assert_zero exit_code $?
  shifu_assert_string_contains help_pos "$actual" 'ACTION
    action
    Allowed: start, stop, restart'
  shifu_assert_string_contains help_rem "$actual" 'REMAINING
    extras
    Allowed: dry-run, verbose'
}

# Testing utilities
shifu_skip_test() {
  # skip current test, or parameterized case
  echo "SHIFU_TEST_SKIPPED"
  exit 0
}

shifu_parameterize_test() {
  # run test function over many test cases, test cases are separated with --.
  # Test case args that contain multiple words should be passed as a single string
  # and unpacked with an @-prefixed name in shifu_test_params for word-splitting
  # Usage:
  # shifu_parameterize_test <test function> \
  # -- <case_name> args...
  # -- <case_name> args...
  pt_test_name=$1; shift
  pt_passed=0
  pt_failed=0
  while [ $# -ne 0 ]; do
    if [ "$1" != "--" ]; then
      echo "shifu_parameterize_test: expected --, got $1"
      exit 1
    fi
    shift
    pt_case_name=$1; shift
    p_run_name=""
    pt_count=0
    for pt_arg in "$@"; do
      [ "$pt_arg" = "--" ] && break
      pt_count=$((pt_count + 1))
    done
    pt_case_output=$(
      errors=0
      unset pt_output_buffer
      "$pt_test_name" "$@"
      exit $errors
    )
    pt_case_errors=$?
    case "$pt_case_output" in
      *SHIFU_TEST_SKIPPED*) ;;
      *)
        if [ $pt_case_errors -eq 0 ]; then
          pt_passed=$((pt_passed + 1))
          if [ "${shifu_verbose_tests:-}" = true ]; then
            printf "   $shifu_green%-4s$shifu_reset%s\n" "+" "$pt_case_name"
          fi
        else
          pt_failed=$((pt_failed + 1))
          printf "   $shifu_red%-4s$shifu_reset%s\n" "x" "$pt_case_name"
          [ -n "$pt_case_output" ] && echo "$pt_case_output"
        fi
        ;;
    esac
    shift $pt_count
  done
  echo "PARAMETERIZED_TEST_COUNTS $pt_passed $pt_failed"
}

shifu_test_params() {
  # variable names before -- are assigned from positional args passed after --
  # @-prefixed names are prepared for word-splitting via _shifu_set_for_looping
  ua_count=0
  while [ "$1" != "--" ]; do
    eval "ua_var_$ua_count=$1"
    ua_count=$((ua_count + 1))
    shift
  done
  shift
  if [ "$pt_count" -ne "$ua_count" ]; then
    echo "shifu_test_params: expected $ua_count args, got $pt_count"
    exit 1
  fi
  ua_idx=0
  while [ $ua_idx -lt $ua_count ]; do
    eval "ua_full=\$ua_var_$ua_idx"
    case "$ua_full" in
      @*)
        ua_name=${ua_full#@}
        eval "$ua_name=\$1"
        _shifu_set_for_looping "$ua_name" "$ua_name"
        ;;
      *)
        eval "$ua_full=\$1"
        ;;
    esac
    shift
    ua_idx=$((ua_idx + 1))
  done
}

shifu_test_format_args() {
  # format "$@" as bracketed, space-separated tokens, e.g. [one] [two]; empty for none.
  # reveals argument boundaries that "$*" / var="$@" would collapse into one string
  fa_out=""
  for fa_arg in "$@"; do
    fa_out="${fa_out:+$fa_out }[$fa_arg]"
  done
  printf '%s' "$fa_out"
}

shifu_assert_empty() {
  # 1: identifier, 2: value
  [ -z "$2" ] && return
  [ "${shifu_trace_tests:-}" = true ] && set +x
  shifu_report_context "${p_run_name:+$p_run_name }$1: expected empty, got" "${#1}"
  errors=$(($errors + 1))
  [ "${shifu_trace_tests:-}" = true ] && set -x || return 0
}

shifu_assert_zero() {
  # 1: identifier, 2: value
  [ $2 -eq 0 ] && return
  [ "${shifu_trace_tests:-}" = true ] && set +x
  shifu_report_context "${p_run_name:+$p_run_name }$1: expected zero value, got" $2
  errors=$(($errors + 1))
  [ "${shifu_trace_tests:-}" = true ] && set -x || return 0
}

shifu_assert_non_zero() {
  # 1: identifier, 2: value
  [ $2 -ne 0 ] && return
  [ "${shifu_trace_tests:-}" = true ] && set +x
  shifu_report_context "${p_run_name:+$p_run_name }$1: expected non-zero value, got" $2
  errors=$(($errors + 1))
  [ "${shifu_trace_tests:-}" = true ] && set -x || return 0
}

shifu_assert_equal() {
  # 1: identifier, 2: first, 3: second
  [ "$2" = "$3" ] && return
  [ "${shifu_trace_tests:-}" = true ] && set +x
  shifu_report_context "${p_run_name:+$p_run_name }$1: expected values to be equal, got" \
    "${2:-<empty>}" "${3:-<empty>}"
  errors=$(($errors + 1))
  [ "${shifu_trace_tests:-}" = true ] && set -x || return 0
}

shifu_assert_strings_equal() {
  # 1: identifier, 2: first, 3: second
  [ "${shifu_trace_tests:-}" = true ] && set +x
  shifu_assert_equal "$1" "\"$2\"" "\"$3\""
  [ "${shifu_trace_tests:-}" = true ] && set -x || return 0
}

shifu_assert_string_contains() {
  # 1: identifier, 2: string to search in, 3: string to search for
  case "$2" in
    *"$3"*) return 0 ;;
  esac
  [ "${shifu_trace_tests:-}" = true ] && set +x
  shifu_report_context "${p_run_name:+$p_run_name }$1: expected string to be contained" \
    "string: \"${2:-<empty>}\"" "search: \"${3:-<empty>}\""
  errors=$(($errors + 1))
  [ "${shifu_trace_tests:-}" = true ] && set -x || return 0
}

shifu_assert_string_not_contains() {
  # 1: identifier, 2: string to search in, 3: string to search for
  case "$2" in
    *"$3"*) ;;
    *) return 0 ;;
  esac
  [ "${shifu_trace_tests:-}" = true ] && set +x
  shifu_report_context "${p_run_name:+$p_run_name }$1: expected string to not be contained" \
    "string: \"${2:-<empty>}\"" "search: \"${3:-<empty>}\""
  errors=$(($errors + 1))
  [ "${shifu_trace_tests:-}" = true ] && set -x || return 0
}

shifu_report_success() {
  # 1: function name
  if [ "${shifu_verbose_tests:-}" = true ]; then
    printf "$shifu_green%-7s$shifu_reset%s\n" pass "$1"
  fi
}

shifu_report_failure() {
  # 1: function name
  printf "$shifu_red%-7s$shifu_reset%s\n" fail "$1"
}

shifu_report_context() {
  # 1: header
  pt_line=$(printf "$shifu_grey%7s%s$shifu_reset\n" "" "$1"); shift
  for argument in "$@"; do
    pt_line="$pt_line
$(printf "$shifu_grey%10s%s$shifu_reset\n" "" "$argument")"
  done
  if [ "${pt_output_buffer+set}" = set ]; then
    pt_output_buffer="${pt_output_buffer:+$pt_output_buffer
}$pt_line"
  else
    echo "$pt_line"
  fi
}

shifu_run_test() {
  # 1: test function
  errors=0
  [ "${shifu_trace_tests:-}" = true ] && set -x
  "$1"
  exit_code=$?
  [ "${shifu_trace_tests:-}" = true ] && set +x
  errors=$(($errors + $exit_code))
  return $errors
}

shifu_run_test_and_report() {
  # 1: test function
  test_func=$1
  test_skipped=false
  test_output=$(shifu_run_test "$test_func")
  test_result=$?
  pt_last_line=${test_output##*"
"}
  case "$pt_last_line" in
    PARAMETERIZED_TEST_COUNTS*)
      test_output=${test_output%"$pt_last_line"}
      test_output=${test_output%"
"}
      pt_passed=${pt_last_line#PARAMETERIZED_TEST_COUNTS }
      pt_failed=${pt_passed#* }
      pt_passed=${pt_passed%% *}
      n_passed=$(($n_passed + $pt_passed))
      n_failed=$(($n_failed + $pt_failed))
      n_tests=$(($n_tests + $pt_passed + $pt_failed))
      ;;
    SHIFU_TEST_SKIPPED*)
      test_output=""
      test_skipped=true
      ;;
    *)
      n_tests=$(($n_tests + 1))
      if [ $test_result -eq 0 ]; then
        n_passed=$(($n_passed + 1))
      else
        n_failed=$(($n_failed + 1))
      fi
      ;;
  esac
  if [ "$test_skipped" != true ]; then
    if [ $test_result -eq 0 ]; then
      shifu_report_success "$test_func"
    else
      shifu_report_failure "$test_func"
    fi
  fi
  [ -n "$test_output" ] && echo "$test_output"
}

shifu_run_test_suite() {
  while true; do
    case "${1:-}" in
      -v) shifu_verbose_tests=true ;;
      -x) shifu_trace_tests=true ;;
      *) break ;;
    esac; shift
  done

  shifu_set_test_functions "$@"
  n_tests=0
  n_passed=0
  n_failed=0
  for test_function in $test_functions; do
    shifu_run_test_and_report "$test_function"
  done

  if [ $n_failed -eq 0 ]; then
    color="$shifu_green"
    percent_passed=100
  elif [ $n_tests -eq 0 ]; then
    color="$shifu_red"
    percent_passed=0
  else
    color="$shifu_red"
    percent_passed=$((n_passed * 100 / n_tests))
  fi
  summary=$(printf " %3s%% (%s/%s) tests passed " "$percent_passed" "$n_passed" "$n_tests")
  pad_len=$(( (63 - ${#summary}) / 2 ))
  pad=$(printf '%.*s' $pad_len "================================")
  printf "%s%s%s%s%s\n" "$pad" "$color" "$summary" "$shifu_reset" "$pad"
  exit $n_failed
}

shifu_read_test_functions() {
  test_functions=$(grep -E "^test_.* ?\(\)" "$this_script" | sed 's/() {$//' | sed 's/() $//' | sed 's/ $//')
}

shifu_set_test_functions() {
  if [ $# -gt 0 ]; then
    test_functions="$@"
  else
    shifu_read_test_functions
  fi
  [ -n "${ZSH_VERSION:-}" ] && eval "test_functions=( \${=test_functions} )"
}

this_script="$0"  # at global scope for zsh compatibility
shifu_run_test_suite "$@"
