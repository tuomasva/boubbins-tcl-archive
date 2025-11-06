set quote(kanava) "#sb32"

bind join - "$::quote(kanava) *" quote:join
proc quote:join {nick host hand chan} {
 global beenof
 if {[onchansplit $nick] || [isbotnick $nick]} { return 0 }
 set nick [string tolower $nick]
 if {[info exists beenof($nick)]} { set been "[expr [unixtime] - $beenof($nick)]" } else { set been 600 }
 if {$been > 540} {
  set file [open "/home/boubbin/mieshuara/logs/sb32.log" r]
  set x 0
  while {![eof $file]} {
   set q [gets $file]
   set nik [lindex [split $q] 1]
   if {[string match -nocase "$nik" "<$nick>"]} {
   set nik [string map {< "" > ""} "[lindex [split $q] 1]"]
    incr x
    set quote($nick$x) "$q"
   }
  }
  close $file
  set mika [rand $x]
  set rivi $quote($nick$mika)
  putmsg $chan "\"[join [lrange [split $rivi] 2 end]]\" (c) $nick"
  set beenof($nick) "[unixtime]"  
 }
}
