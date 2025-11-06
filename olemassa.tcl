bind pub -|- !olemassa olemassa:pub
proc olemassa:pub {nick host hand chan text} {
 global olemassa
 set text [lindex [split $text] 0]
 set olemassa([string tolower $text]) "$chan"
 utimer 25 "olemassa:unset \"$text\""
 if {[validchan $chan]} {
  if {[botonchan $text]} {
   set olemassa(pois) "0"
   putserv "PART $text"
  } else { return 0 }
 } else {
  set olemassa(pois) "1"
  channel add $text
 }
}
proc olemassa:unset {chan} {
 global olemassa
 if {[info exists olemassa($chan)]} { unset olemassa($chan) }
}
bind raw - 329 olemassa:raw
proc olemassa:raw {server event text} {
 global olemassa
 set chan [string tolower [lindex [split $text] 1]]
 if {[info exists olemassa($chan)]} {
  set aika [lindex [split $text] 2]
  set dura [expr [unixtime] - $aika]
  set fura [duration $dura] 
  putmsg $olemassa($chan) "Kanava $chan ollut olemassa $fura."
  if {$olemassa(pois)} {
   channel remove $chan
  }
  unset olemassa($chan)
 }
}
