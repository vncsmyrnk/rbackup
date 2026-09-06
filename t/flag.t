#!/usr/bin/env elvish
# vim: set ft=elvish:

use github.com/tesujimath/elvish-tap/tap
use ../lib/flag

var test-spec = [
  [&short=t &long=text &arg-required &default-value=default &env=FLAG_TEST_TEXT]
  [&short=b &long=boolean &default-value=$false &env=FLAG_TEST_BOOLEAN]
  [&short=o &arg-required]
  [&long=unset &env=FLAG_TEST_UNSET]
]

fn setup-env {
  unset-env FLAG_TEST_TEXT
  unset-env FLAG_TEST_BOOLEAN
  unset-env FLAG_TEST_UNSET
}

fn test-rbackup-spec {
  var allowed-keys = [
    &short
    &long
    &arg-required
    &default-value
    &env
  ]
  for option $flag:rbackup-spec {
    tap:assert (has-key $option short)
    tap:assert (has-key $option long)
    for key [(keys $option)] {
      tap:assert (has-key $allowed-keys $key)
    }
  }
}

tap:run [
  [&d='parse rejects an empty argument list' &f={
    setup-env
    var err = ?(flag:parse $test-spec)
    tap:assert (not-eq $err $ok)
    tap:assert-expected $err[reason][content] 'no arguments provided.'
  }]
  [&d='parse applies defaults and returns all positional arguments' &f={
    setup-env
    var opts positional = (flag:parse $test-spec command first second)
    tap:assert-expected $opts [
      &text=default
      &boolean=$false
      &o=$nil
      &unset=$nil
    ]
    tap:assert-expected $positional [command first second]
  }]
  [&d='parse accepts required arguments by short and long names' &f={
    setup-env
    var short-opts short-positional = (flag:parse $test-spec -t short command)
    var long-opts long-positional = (flag:parse $test-spec --text long command)
    var short-only-opts short-only-positional = (flag:parse $test-spec -o value command)
    tap:assert-expected $short-opts[text] short
    tap:assert-expected $long-opts[text] long
    tap:assert-expected $short-only-opts[o] value
    tap:assert-expected $short-positional [command]
    tap:assert-expected $long-positional [command]
    tap:assert-expected $short-only-positional [command]
  }]
  [&d='parse enables boolean options by short and long names' &f={
    setup-env
    var short-opts short-positional = (flag:parse $test-spec -b command)
    var long-opts long-positional = (flag:parse $test-spec --boolean command)
    tap:assert-expected $short-opts[boolean] $true
    tap:assert-expected $long-opts[boolean] $true
    tap:assert-expected $short-positional [command]
    tap:assert-expected $long-positional [command]
  }]
  [&d='parse reads string defaults from the environment' &f={
    setup-env
    set-env FLAG_TEST_TEXT environment
    set-env FLAG_TEST_UNSET from-nil
    var opts positional = (flag:parse $test-spec command)
    tap:assert-expected $opts[text] environment
    tap:assert-expected $opts[unset] from-nil
    tap:assert-expected $positional [command]
    unset-env FLAG_TEST_TEXT
    unset-env FLAG_TEST_UNSET
  }]
  [&d='parse converts supported boolean environment values' &f={
    setup-env
    set-env FLAG_TEST_BOOLEAN true
    var true-opts true-positional = (flag:parse $test-spec command)
    set-env FLAG_TEST_BOOLEAN 1
    var one-opts one-positional = (flag:parse $test-spec command)
    set-env FLAG_TEST_BOOLEAN false
    var false-opts false-positional = (flag:parse $test-spec command)
    tap:assert-expected $true-opts[boolean] $true
    tap:assert-expected $one-opts[boolean] $true
    tap:assert-expected $false-opts[boolean] $false
    tap:assert-expected $true-positional [command]
    tap:assert-expected $one-positional [command]
    tap:assert-expected $false-positional [command]
    unset-env FLAG_TEST_BOOLEAN
  }]
  [&d='command-line arguments override environment defaults' &f={
    setup-env
    set-env FLAG_TEST_TEXT environment
    var opts positional = (flag:parse $test-spec --text command-line command)
    tap:assert-expected $opts[text] command-line
    tap:assert-expected $positional [command]
    unset-env FLAG_TEST_TEXT
  }]
  [&d='rbackup-spec contains only supported keys and short options' &f={
    test-rbackup-spec
  }]
]
