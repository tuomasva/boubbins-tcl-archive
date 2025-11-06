set idlaus(haku) 0

bind pub - !idlaus idlaus:pub
bind raw - 317 idlaus:raw:317
bind raw - 401 idlaus:raw:401

proc idlaus:raw:401 {a b c} {
 global idlaus
 if {[info exists idlaus(haku)]} {
  if {$idlaus(haku)&&([strlwr [lindex [split $c] 1]]==[strlwr $idlaus(nick)])} {
   putmsg $idlaus(chan) "nickkii eioo."
   set idlaus(haku) 0
   if {[utimerexists $idlaus(timer)]!=""} {killutimer $idlaus(timer)}
   return 0
  } else {return 0}
 } else {return 0}
}

proc idlaus:raw:317 {a b c} {
 global idlaus
 if {[info exists idlaus(haku)]} {
  if {$idlaus(haku)&&([strlwr [lindex [split $c] 1]]==[strlwr $idlaus(nick)])} {
   set idle [lindex [split $c] 2]
   set sing [lindex [split $c] 3]
   set idles [string map {seconds "s " second "s " minutes "m " minute "m " hours "t " hour "t " days "pv " day "pv " weeks "vko " years "v " year "vko " week "vko " " " ""} [duration $idle]]   
   set sings [string map {seconds "s " second "s " minutes "m " minute "m " hours "t " hour "t " days "pv " day "pv " weeks "vko " years "v " year "vko " week "vko " " " ""} [duration [expr [unixtime]-$sing]]]
   putmsg $idlaus(chan) ": Henkilö $idlaus(nick) : idlaunnut $idles (ollut ircissä : $sings) :"
   set idlaus(haku) 0
   if {[utimerexists $idlaus(timer)]!=""} {killutimer $idlaus(timer)}
   return 1
  } else {putlog "hmm1"}
 } else {putlog "hmm2"}
}
proc idlaus:pub {nick host hand chan text} {
 global idlaus
 if {$idlaus(haku)} {putmsg $chan "venaa vähä haen just toisii tietoi"; return 0}
 if {[string length $text]==1} {putmsg $chan "joku [expr [rand 45]+1]minsaa"; return 0}
 if {[isbotnick $text]} {putmsg $chan "0"; return 0}
 set idlaus(haku) 1
 set idlaus(nick) [lindex [split $text] 0]
 set idlaus(chan) $chan
 putserv "WHOIS $idlaus(nick) $idlaus(nick)"
 set idlaus(timer) [utimer 8 idlaus:nollaa]
}
proc idlaus:nollaa {} {global idlaus; set idlaus(haku) 0}

