bind pubm - "#do2 *" poissa_
proc poissa_ {nick host hand chan text} {
 if {$hand == "*"} { return 0 }
 global poissa
 set 1 [string tolower [lindex [split $text] 0]]
 regsub -all -- {ä} $1 "a" 1a
 set 2 [lindex [split $text] 1]
 if {$1 == "-poissa"} {
  set syy [lrange [split $text] 1 end]
  set poissa([string tolower $nick]) "[unixtime] [join $syy]"
  setuser $hand XTRA poissa "[unixtime] [join $syy]"
  putserv "NOTICE $nick :Tilasi on away. Pidä hauskaa :)"
  return
 } elseif {$1a == "-missa"} {
  if {[info exists poissa([string tolower $2])]} {
   set syy "[lrange [split $poissa([string tolower $2])] 1 end]"
   set aika "[duration [expr [unixtime] - [lindex [split $poissa([string tolower $2])] 0]]]"
   set idle [getchanidle $2 $chan] 
   putserv "PRIVMSG $chan ::: $2 on poissa \"[join $syy]\" :: Away-aika $aika ::"
   return 1
  } elseif {[getuser [nick2hand $2] xtra poissa] != ""} {
   set syy "[lrange [split "[getuser [nick2hand $2] xtra poissa]"] 1 end]"
   set aika "[duration [expr [unixtime] - [lindex [split "[getuser [nick2hand $2] xtra poissa]"] 0]]]"
   set idle [getchanidle $2 $chan]
   putserv "PRIVMSG $chan ::: $2 on poissa \"[join $syy]\" :: Away-aika $aika ::"
  } else { putserv "NOTICE $nick :Ei away-tietoja henkilöstä $2." }
 } elseif {[info exists poissa([string tolower $nick])] || [getuser $hand xtra poissa] != ""} {
  if {[info exists poissa([string tolower $nick])]} {
   set aika "[duration [expr [unixtime] - [lindex [split $poissa([string tolower $nick])] 0]]]"
  } else {
   set aika "[duration [expr [unixtime] - [lindex [split "[getuser $hand xtra poissa]"] 0]]]"
  }
  putserv "NOTICE $nick :Tervetuloa takaisin! Olit poissa :: $aika ::"
  if {[info exists poissa([string tolower $nick])]} { unset poissa([string tolower $nick]) }
  if {[getuser $hand xtra poissa] != ""} { setuser $hand xtra poissa "" }
 }
}
