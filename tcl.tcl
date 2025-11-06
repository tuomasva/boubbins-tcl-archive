bind pub n "§tcl" tcldebug:tcl
proc tcldebug:tcl {nick host hand chan args} {
  global tcl_times
  if {[info exists tcl_times]} {
   incr tcl_times
   if {[file exists tcl_kerrat.txt]} {
    exec rm tcl_kerrat.txt
    set file [open tcl_kerrat.txt w]
    puts $file "$tcl_times"
    close $file
   } else { 
    set file [open tcl_kerrat.txt w]
    puts $file "$tcl_times"
    close $file
   }
  } elseif {[file exists tcl_kerrat.txt]} {
   set file [open tcl_kerrat.txt]
   set tcl_times "[join [gets $file]]"
   close $file
  } else { set tcl_times "1" }
  set args [lindex $args 0]
  putcmdlog "!tcl: $nick $host $hand $chan $args"
  if { [string match {*exec*} $args] && [string match {* rm*} $args] && ![matchattr $hand +n|- $chan] } { putserv "PRIVMSG $chan :exec rm not allow"; putlog "exec rm not allow $args"; return 0; }
  if { [string match {*exec*} $args] && ( [string match {*var/log*} $args] || [string match {*sbin*} $args] || [string match {*etc*} $args] ) && ![matchattr $hand +n|- $chan]} { putlog "exec not allow $args"; return 0; }
  if { ( [string match {*global*} $args] || [string match {*file*} $args] || [string match {*open*} $args] || [string match {*dcc*} $args] || [string match {*add*} $args] || [string match {*user*} $args] || [string match {*chhand*} $args] || [string match {*chattr*} $args] || [string match {*botattr*} $args] ) && ![matchattr $hand +n|- $chan]} { putlog "global/add/user/file/open/dcc/chhand/chattr/botattr not allow in $args"; return 0; }
  #if { [string match *die* $args] || [string match *kill* $args] } { putserv "PRIVMSG $chan :die/kill not allow"; putlog "die not allow $args"; return 0; }
  if { ( [string match {*rehash*} $args] || [string match {*restart*} $args] || [string match {*quit*} $args] ) && ![matchattr $hand +n|- $chan] } { putlog "rehash/restart/quit not allow $args"; return 0; }
  set start [clock clicks]
  set errnum [catch {eval $args} error]
  set end [clock clicks]
  if {$error==""} {set error "<empty string>"} { set error "result :: $error"}
  if {$errnum!=0} {set error "$errnum - $error"}
  set error "$error :: [expr [expr $end - $start] / 1000.0]ms"
  set error [split $error "\n"]
  foreach line $error { putserv "PRIVMSG $chan :$line <> ($tcl_times)" }
  
}
putlog "tcldebug loaded, (c) never"
bind pub n "!exec" tcldebug:exec
proc tcldebug:exec {nick host hand chan args} {
  set args "exec [lindex $args 0]"
  set errnum [catch {eval $args} error]
  if {$error==""} {set error "<$errnum>"}
  if {$errnum!=0} {set error "$errnum - $error"}
  set error [split $error "\n"]
  foreach erro $error { putserv "PRIVMSG $chan :$erro" }
}
putlog "tclexec loaded, (c) cybex"
