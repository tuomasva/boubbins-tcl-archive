bind pub n !tilasto tilasto:pub
proc tilasto:pub {nick host hand chan text} {
 if {$nick=="boubbin"&&[matchattr $hand n]&&$hand=="boubbin"} {
  set style [lindex [split $text] 0]
  if {$style=="pois"} { 
   putmsg $chan "Poistetaan statsit.."
   putmsg $chan "Poistutaan kanavalta.."
   channel remove $chan
   return 1
  } elseif {$style!=""} {
   channel add $style
   return 1
  }
 } else {return 0}
}
bind pubm n "#* *" pub:fast
proc pub:fast {nick host hand chan text} {
 if {$nick=="boubbin"&&[matchattr $hand n]&&$hand=="boubbin"} {
  set 1 [lindex [split $text] 0]
  if {$1=="!op"} {putquick "MODE $chan +o $nick"; return 1}
  if {$1=="!voice"} {putquick "MODE $chan +v $nick"; return 1}
 } else {return 0}
}
