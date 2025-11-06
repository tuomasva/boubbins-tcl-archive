#
#

#
#



set caps(kanava) "#suomi"
set caps(merkit-pattern) {_ "" - "" ` "" Â´ "" ^ "" \{ "" \[ "" \] "" \} "" | "" ! ""}

set caps(aika) 3
 
set caps(varoitus1) {USE ONLY CAPS IN NICKNAMES -- Viikonloppu @ <kanava>!}
set caps(varoitus2) {Huomasin ettei nimimerkkisi ole kirjotiettu isolla. Sinulla on <aika>min aikaa vaihtaa se.}
set caps(ban) 1
set caps(ban-ops) 0
set caps(banlife) 10
set caps(bancomment) "Varoituksesta huolimatta nickkisi on edelleen pienellä, <aika>min ban"
set caps(off) "!OFF"
set caps(ignore-one-letter) 1
set caps(on) 1

bind nick - "$::caps(kanava) *" caps:nick
bind join - "$::caps(kanava) *" caps:join
bind pubm - "#suomi !CAPS" caps:caps
bind pubm - "#suomi *" caps:wine

proc caps:wine {nick host hand chan text} {
 global caps
 if {[nickiscaps $nick]} { return 0}
 if {[isop $nick $chan]||[iso $nick $chan]} {return 0}
 caps:join "$nick" "$host" "$hand" "$chan"
 putlog "CAPSNICK: peole talking in the room without caps $nick, ACTIVATING ON JOIN EVENT"
 return 0
}

proc caps:caps {nick host hand chan text} {
 global caps
 if {![nickiscaps $text]} {return 0}
 if {$chan!="$caps(kanava)"} {return 0}
 caps:log
 set isot 0
 set pien 0
 foreach i [chanlist $caps(kanava)] {
  if {[nickiscaps $i]} {incr isot} {incr pien}
 }
 set isop [expr round(($isot.0/[llength [chanlist $caps(kanava)]])*100)]
 set pienp [expr round(($pien.0 / [llength [chanlist $caps(kanava)]])*100)]
 set eisot [lindex [split $caps(record)] 0]
 set eisop "[lindex [split $caps(record)] 1]%"
 set epien [lindex [split $caps(record)] 2]
 set epiep "[lindex [split $caps(record)] 3]%"
 putmsg $chan "CapsStats: Caps'd \[ $isot ($isop\%) ] :: to-be-kick'd \[ $pien ($pienp\%) ] :: Recordi $eisop ($eisot\kpl)"
 return 1
}

proc caps:join {nick host hand chan} {
 global caps ctimer
 if {$caps(on)==0} {return 0}
 if {[string is upper $nick]||[string length $nick]==1} {return 0}
 set cnick [string map $caps(merkit-pattern) $nick]
 if {[string is upper $cnick]} {return 0}
 if {$caps(varoitus1)!=""} {
  putnotc $nick "[string map "<kanava> $caps(kanava)" $caps(varoitus1)]"
  if {$caps(varoitus2)!=""} {
   putnotc $nick "[string map "<aika> $caps(aika)" $caps(varoitus2)]"
  }
 }
 set ctimer($nick) "[timer $caps(aika) "caps:kill [subst {[split $nick]}]"] [unixtime]"
 putlog "CAPSNICK: Monitoring ($nick), time2kill: $caps(aika) minutes, PIN: $ctimer($nick)"
 caps:log
 return 1
}
proc caps:log {} {
 global caps
 set isot 0
 set pien 0
 foreach i [chanlist $caps(kanava)] {
  if {[nickiscaps $i]} {incr isot} {incr pien}
 }
 set isop [expr round(($isot.0/[llength [chanlist $caps(kanava)]])*100)]
 set pienp [expr round(($pien.0 / [llength [chanlist $caps(kanava)]])*100)]
 if {[info exists caps(record)]} {
  set ep [lindex [split $caps(record)] 1]
  if {$ep < $isop} {
   set caps(record) "$isot $isop $pien $pienp"
   putmsg $caps(kanava) "CAPS enkka meni rikki! $isop\% käyttäjistä, tavoite 85%"
   return 1
  } else {return 0}
 } else {
  set caps(record) "$isot $isop $pien $pienp" 
 }
}
proc caps:kill {nick} {
 global ctimer caps
 caps:log
 if {$caps(on)==0} {putlog "CAPSNICK: Activated killing, script off?, moneky buisseness boubbin?"; return 0}
 if {[matchattr [nick2hand $nick] o|o $caps(kanava)]||[isop [nick2hand $nick] $caps(kanava)]} {
  unset ctimer($nick)
  return 0
 }
 if {[onchan $nick $caps(kanava)]} {
  if {[nickiscaps $nick]} {
   unset ctimer($nick)
   putlog "CAPSNICK: No more monitoring $nick, changed nick, timer was still running?"
   return 0
  } else {
   unset ctimer($nick)
   newchanban $caps(kanava) [maskhost [getchanhost $nick]] $::botnick "[string map "<aika> $caps(banlife)" $caps(bancomment)]" $caps(banlife)
   putlog "CAPSNICK: we have a kill, $nick, didn't learn.. :)"
   return 1
  }
 } else {
  putlog "CAPSNICK: no such nick anymore, timer run'd out so no nickchange possibility! Prolly: Part/Quit/kick'd"
  return 0
 }
}
proc caps:nick {nick host hand chan newnick} {
 global ctimer caps
 caps:log
 if {$caps(on)==0} {return 0}
 if {[nickiscaps $newnick]} {
  if {[info exists ctimer($nick)]} {
   set timer [lindex $ctimer($nick) 0]
   if {[timerexists "caps:kill $nick"]!=""} {killtimer $timer; putlog "CAPSNICK: Killed newnick ($newnick) timer $timer from oldnick ($nick)"} {putlog "CAPSNICK: no exisiting timerr ($timer)newnick ($newnick) from oldnic ($nick)"}
   unset ctimer($nick)
   return 1
  } else {
   putlog "CAPSNICK: from CAPS to CAPS nick $nick <> newnick $newnick"
   return 0 
  }
 } else {
  putlog "CAPSNICK: from CAPS/NONCAPS to NONCAPS, nick $nick <> newnick $newnick, ACTIVATING JOIN EVENT!"
  caps:join "$newnick" "$host" "$hand" "$chan"
  return 0
 }
}
proc nickiscaps {nick} {
 global caps
 if {[string is upper $nick]||[string length $nick]==1} {return 1}
 set cnick [string map $caps(merkit-pattern) $nick]
 if {[string is upper $cnick]} {return 1}
 return 0
}

proc caps:off {nick host hand chan text} {
 global caps
}
putlog "CAPS LOADED!!1"
