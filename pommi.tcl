set pommi(kanavat) "#dev-tcl #do2 #sme05l #carrols #mgs.fi #espoo #suomi"
set pommi(aikamax) "50"
set pommi(aikamin) "30"
set pommi(minvarit) "2"
set pommi(varit) {keltainen punainen sininen musta violetti pinkki valkoinen harmaa beige ruskea}
set pommi(maxvarit) "4"
bind pub - !katkaise pommi:katkaise
bind pub - !pommi pommi:aseta

proc pommi:aseta {nick host hand chan text} {
 global pommi
 if {[lsearch -exact $pommi(kanavat) $chan]<0} {return 0}
 if {![isop $nick $chan]&&![iso $nick $chan]} {return 0}
 set 1 [lindex [split $text] 0]
 if {![onchan $1 $chan]} {putmsg $chan "Et voi asettaa pommia henkilölle joka ei ole täällä"; return 0}
 if {[isbotnick $1]} {putkick $chan $nick "KABOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOM!"; return 0}
 set ghost [getchanhost $1]
 set gnick $1
 if {[info exists pommi($ghost:pommi)]} {putmsg $chan "Henkilöllä ($gnick) on jo pommi housuissaan "; return 0}
 if {[string length $gnick]<=1} {return 0}
 set aika [expr ([rand [expr $pommi(aikamax) - $pommi(aikamin)]]) + $pommi(aikamin)]
 set pommi($ghost:nick) $gnick
 set pommi($ghost:kanava) $chan
 set pommi($ghost:asettaja) [strlwr $nick]
 set pommi($ghost:pommi) 1
 set pommi($ghost:varit) [pommi:randvarit]
 set pommi($ghost:oikeavari) [strlwr [lindex $pommi($ghost:varit) [rand [llength $pommi($ghost:varit)]]]]
 putquick "PRIVMSG $chan :\001ACTION asettaa henkilön $gnick housuihin aikapommin .."
 putquick "PRIVMSG $chan :$gnick: sinun on purettava pommi katkaisemalla oikea johto komennolla !katkaise <väri>, johtojen värit ovat: \"$pommi($ghost:varit)\", aikaa tähän on $aika\sekunttia"
 set pommi($ghost:timer) "[utimer $aika "pommi:laukaise [subst $ghost]"]"
}
proc pommi:katkaise {nick host hand chan text} {
 global pommi
 set ghost $host
 set text [encoding convertto $text]
 if {[info exists pommi($ghost:pommi)]} {
  if {$pommi($ghost:pommi)} {
   set johto [strlwr $text]
   if {$johto==""} {putmsg $chan "$nick: Tuo ei ole väri"; return 0}
   if {[lsearch -exact $pommi($ghost:varit) $johto]<0} {putmsg $chan "$nick: pommissa ei ole tuon väristä johtoa"; return 0}
   if {$johto==$pommi($ghost:oikeavari)} {
    putmsg $pommi($ghost:kanava) "*NAKS!* $nick purit sen!"
    if {[strlwr $nick]!=$pommi($ghost:asettaja)} {putkick $pommi($ghost:kanava) $pommi($ghost:asettaja) "Sori, pommi purettu!"}
    killutimer $pommi($ghost:timer)
    array unset pommi $ghost\*
    return 1
   } else {
    putkick $pommi($ghost:kanava) $pommi($ghost:nick) "*NAKS!* *KA-BOOOOM!* (oikea väri: $pommi($ghost:oikeavari))"
    killutimer $pommi($ghost:timer)
    array unset pommi $ghost\*
    return 1
   }
  } else {putnotc $nick "Sinullahan ei ole housuissasi pommia"; return 0}
 } else {return 0}
}

proc pommi:laukaise {ghost} {
 global pommi
 if {[info exists pommi($ghost:pommi]} { if {$pommi($ghost:pommi)} {return 0} } 
 if {[onchan $pommi($ghost:nick) $pommi($ghost:kanava)]} {
  set reason "*KA-BOOOOOOOM*"
  putkick $pommi($ghost:kanava) $pommi($ghost:nick) $reason
 }
 array unset pommi $ghost\*
 return 1
}
proc pommi:randvarit {} {
 global pommi
 set langat {}
 set vareja [expr [rand $pommi(maxvarit)] + $pommi(minvarit)]
 set i 0
 set g $pommi(varit)
 while {$i<$vareja} {
  incr i
  set randomindex [rand [llength $g]]
  lappend langat [lindex $g $randomindex]
  set g [lreplace $g $randomindex $randomindex]
 }
 return $langat
}
