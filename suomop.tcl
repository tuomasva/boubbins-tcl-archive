bind msg - hj‰lp msg:apu
bind msg - kyll‰ msg:kylla
bind msg - ei msg:ei

proc msg:apu {nick host hand text} {
 if {[isop $nick #suomi]||[iso $nick #suomi]} {
  global ei kylla
  if {![info exists kylla]} {set kylla 0}
  if {![info exists ei]} {set ei 0}
  putmsg $nick "Anonyymi‰‰nestys k‰ynniss‰ #suomi kanavan operaattoreille"
  putmsg $nick "Kysymys: Pit‰isikˆ kanavalle nimet‰ uusia operaatoreita?"
  putmsg $nick "vastausvaihtoehdot: kyll‰ ja ei (ilman !-merkkej‰), mik‰li vastaat kyll‰ lis‰‰ per‰‰n nicki/nikcit jotka mielest‰si olisivat hyvi‰ operaatoreita. (ei pakollinen)"
  putmsg $nick "tilanne: Kyll‰ ($kylla), Ei ($ei)"
 }
}

proc msg:kylla {nick host hand text} {
 global kylla voted ei nominees
 if {![info exists voted]} {
  set voted {}
 } elseif {([lsearch $voted $host]=="-1"||$voted=="")&&([isop $nick #suomi]||[iso $nick #suomi])} {
  if {[info exists kylla]} {incr kylla} {set kylla 1}
  if {![info exists ei]} {set ei 0}
  if {[info exists voted]} {lappend voted $host} {set voted $host}
  putmsg $nick "kiitosksia ‰‰nest‰ tilanne: Kyll‰ ($kylla), Ei ($ei)"
  if {$text!=""} {
   foreach i $text {
    set i [strlwr $i]
    if {[info exists nominees($i)]} {incr nominees($i)} {set nominees($i) 1}
   }
  }
  return 1
 } else {putmsg $nick "ei oikeuksia, tai olet jo ‰‰nest‰nyt"; return 0}
}
proc msg:ei {nick host hand text} {
 global ei voted kylla
 if {![info exists voted]} {set voted {}}
 if {([lsearch $voted $host]=="-1"||$voted=="")&&([isop $nick #suomi]||[iso $nick #suomi])} {
  if {[info exists ei]} {incr ei} {set ei 1}
  if {![info exists kylla]} {set kylla 0}
  if {[info exists voted]} {lappend voted $host} {set voted $host}
  putmsg $nick "kiitosksia ‰‰nest‰ tilanne: Kyll‰ ($kylla), Ei ($ei)"
  return 1
 } else {putmsg $nick "ei oikeuksia, tai olet jo ‰‰nest‰nyt"; return 0}
}

