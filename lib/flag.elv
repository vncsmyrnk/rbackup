use str
use flag

var rbackup-spec = [
  [&short=r &long=remote &arg-required &env="RBACKUP_RCLONE_REMOTE"]
  [&short=k &long=keep &arg-required &default-value=1 &env="RBACKUP_KEEP_COUNT"]
  [&short=p &long=prefix &arg-required &default-value="backup" &env="RBACKUP_FILE_PREFIX"]
  [&short=i &long=index &arg-required &default-value=0]
  [&short=g &long=range &arg-required]
  [&short=d &long=dry-run &default-value=$false]
  [&short=j &long=junk-paths &default-value=$false &env="RBACKUP_JUNK_PATHS"]
  [&short=h &long=help &default-value=$false]
]

fn parse {|spec @argv|
  if (== (count $argv) 0) {
    fail "no arguments provided."
  }
  var parsed-opts positional = (flag:parse-getopt $argv $spec)

  var opts = [&]
  for s $spec {
    var name
    if (has-key $s long) {
      set name = $s[long]
    } else {
      set name = $s[short]
    }
    var default-value = $nil
    if (has-key $s default-value) {
      set default-value = $s[default-value]
    }
    if (and (has-key $s env) (has-env $s[env])) {
      var env-value = (get-env $s[env])
      if (and (not-eq $default-value $nil) (eq (kind-of $default-value) 'bool')) {
        set default-value = (or (eq $env-value 'true') (eq $env-value '1'))
      } else {
        set default-value = $env-value
      }
    }
    set opts = (assoc $opts $name $default-value)
  }

  for a $parsed-opts {
    var name
    if (has-key $a[spec] long) {
      set name = $a[spec][long]
    } else {
      set name = $a[spec][short]
    }
    var current-value = $opts[$name]
    if (and (kind-of $current-value 'bool') (eq $a[arg] '')) {
      set opts[$name] = $true
    } else {
      set opts[$name] = $a[arg]
    }
  }

  put $opts $positional
}
