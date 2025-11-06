#
# KENELLE:KENELTƒ:VIESTI:UNIXTIME:KANAVA
#


set note(tiedosto) {db/viestit.db}
set note(kanavat) {}

bind msg fv|fv !vh viesti:help
bind pub fv|fv !viestit viesti:check
bind pub fv|fv !viesti viesti:pub
bind msg fv|fv !viesti viesti:msg
bind msg fv|fv !ok viestit:ok
bind join fv|fv * viesti:join
bind time - * viestit:time


proc viesti:help {nick host hand text} {
 putmsg $nick "\002!viesti <nick/handle> <viesti>\002 :: Komento toimii kanavalla tai privassa, ja se l‰hett‰‰ viestin kohteelle, mik‰li kohde on kanavalla h‰n saa viestin rutiinitarkastuksen ytheydess‰ joka suoritetaan 6h v‰lein, tai kun h‰n joinaa kanavalle tai kysyess‰‰n h‰nelle j‰tettyj‰ viestej‰"
 putmsg $nick "\002!viestit\002 :: Komennolla voit tiedustella sinulle j‰tettyj‰ viesteh‰, toimii vain kanavalla"
 putmsg $nick "\002!ok\002 :: (privaatti) Viestill‰ voit kuitata viestit jotka l‰hetin sinulle, poistan ne kuittauksen yhteydess‰"
 return 1
}


proc viesti:check {nick host hand chan text} {
 global note viestit
 set z [getviestit [strlwr $hand] [strlwr $nick]]
 set a 1
 if {$z} {
  if {$z==1} {set h "uusi viesti"} {set h "uutta viesti‰"}
  putmsg $chan "$nick: Sinulle on ($z) uutta viesti‰ *plim*"
  while {[info exists viestit($a)]} {
   set t $viestit($a)
   set kelle [lindex [split $t :] 0]
   set kenelt [lindex [split $t :] 1]
   set viesti [lindex [split $t :] 2]
   set millon [lindex [split $t :] 3]
   set aika "[clock format $millon -format "%d/%m/%y %H:%S"] ([duration [expr [unixtime]-$millon]])"
   set mista [lindex [split $t :] 4]
   putmsg $nick "($a/$z) L‰hett‰j‰ : \002$kenelt\002 @ $aika (viesti l‰hetettiin kohteesta: $mista) :"
   putmsg $nick ": \"$viesti\" :"
   incr a
   continue
  }
  array unset viestit *
  putmsg $nick "\002Kuittaa\002 ja \002poista\002 viesti(t) komennolla !ok"
  return 1
 } else {putmsg $chan "$nick: Ei uusia viestej‰ *plim*"; return 0}
}


proc viestit:time {minuutti t paiva kuukausi vuosi} {
 global note viestit
 if {$minuutti=="20"&&($t=="00"||$t=="10"||$t=="15"||$t=="20")} {
  putlog "Kello on joko 00:20, 10:20, 15:20 tai 20:20"
  foreach i [chanlist #suomi] {
   set g [nick2hand $i]
   if {[matchattr $g fv|fv #suomi]} {
    putlog "[strlwr $g] [strlwr $i]]"
    set z [getviestit [strlwr $g] [strlwr $i]]
    set a 1
    if {$z} {
     putlog "o viestei nickille $i"
     while {[info exists viestit($a)]} {
      set t $viestit($a)
      set kelle [lindex [split $t :] 0]
      set kenelt [lindex [split $t :] 1]
      set viesti [lindex [split $t :] 2]
      set millon [lindex [split $t :] 3]
      putlog "$kelle <> $kenelt <> $viesti <> $millon <<>> $viestit($a)"
      set aika "[clock format $millon -format "%d/%m/%y %H:%S"] ([duration [expr [unixtime]-$millon]])"
      set mista [lindex [split $t :] 4]
      putmsg $i "($a/$z) L‰hett‰j‰ : \002$kenelt\002 @ $aika (viesti l‰hetettiin kohteesta: $mista) :"
      putmsg $i ": \"$viesti\" :"
      incr a
      continue
     }
     array unset viestit *
     putmsg $i "\002Kuittaa\002 ja \002poista\002 viesti(t) komennolla !ok"
    } else {continue}
   } else {continue}
  }
  return 1
 } else {return 0}
}

proc viesti:join {nick host hand chan} {
 global note viestit
 if {$hand=="*"} {return 0}
 set z [getviestit [strlwr $hand] [strlwr $nick]]
 set a 1
 if {$z} {
  while {[info exists viestit($a)]} {
   set t $viestit($a)
   set kelle [lindex [split $t :] 0]
   set kenelt [lindex [split $t :] 1]
   set viesti [lindex [split $t :] 2]
   set millon [lindex [split $t :] 3]
   set aika "[clock format $millon -format "%d/%m/%y %H:%S"] ([duration [expr [unixtime]-$millon]])"
   set mista [lindex [split $t :] 4]
   putmsg $nick "($a/$z) L‰hett‰j‰ : \002$kenelt\002 @ $aika (viesti l‰hetettiin kohteesta: $mista) :"
   putmsg $nick ": \"$viesti\" :"
   incr a
   continue
  }
  array unset viestit *
  putmsg $nick "\002Kuittaa\002 ja \002poista\002 viesti(t) komennolla !ok"
  return 1
 }
 return 0
}

proc viestit:ok {nick host hand text} {
 global note
 set g [getviestit [strlwr $hand] [strlwr $nick]]
 if {$g} {
  set x 0
  set file1 [open $note(tiedosto) r]
  set file2 [open note.remove w]
  set data [read -nonewline $file1]
  close $file1
  foreach i [split $data \n] {
   set to [lindex [split $i :] 0]
   if {$to=="$hand"||$to=="$nick"} {
    incr x
    continue
   } else {
    puts $file2 $i
    continue
   }
  }
  if {$x==$g} {
   putmsg $nick "($x) Viesti‰ kuitattiin/poistettiin."
  } else {
   putmsg $nick "($x) Viesti‰ kuitattiin/poistettiin."
   putlog "poistetti kaikk mut ei vastannu lukemaa (x $x, g $g) $nick $hand $text"
   putmsg boubbin "poistetti kaikk mut ei vastannu lukemaa (x $x, g $g)"
  }
  close $file2
  file delete $note(tiedosto)
  file rename note.remove $note(tiedosto) 
 } else {
  putmsg $nick "Sinulle ei olle kuittaamattomia viestej‰"; return 0
 } 
}

proc getviestit {hand nick} {
 global note viestit
 if {![file exists $note(tiedosto)]} {return 0}
 set file [open $note(tiedosto) r]
 set data [read -nonewline $file]
 close $file
 set x 0
 foreach i [split $data \n] {
  set to [lindex [split $i :] 0]
  if {$to=="$hand"||$to=="$nick"} {
   incr x
   set viestit($x) "$i"
  } else {continue}
 }
 if {$x} {return $x} {return 0}
}

proc viesti:pub {nick host hand chan text} {
 global note
 if {$hand=="*"} {putnotc $nick "neither enemy, nor friend"; return 0}
 if {$text==""} {putnotc $nick "!viesti <kenelle> <viesti>"; return 0}
 if {[llength [split $text]]==1} {putnotc $nick !viesti <kenelle> <viesti>"; return 0}
 if {([lsearch $note(kanavat) [strlwr $chan]]=="-1")&&($note(kanavat)!="")} {return 0}
 set 0 [lindex [split $text] 0]
 set fix0 [string range $0 0 8]
 set 1-end [lrange [split $text] 1 end]
 if {$fix0=="$nick"} {putmsg $chan "hehe :)"; return 0}
 if {[hand2nick $fix0]=="$nick"} {putmsg $chan "hehe :)"; return 0}
 if {[validuser $fix0]} {

  # Handle viesti
  
  set file [open $note(tiedosto) a]
  set viesti ${1-end}
  puts $file "$fix0:$hand:$viesti:[unixtime]:$chan"
  close $file
  putnotc $nick "Viesti tallessa. Viesti l‰hetet‰‰n kun handle ($fix0) tunnistetaan"
  return 1
 } else {

  # Nick viesti  

  set file [open $note(tiedosto) a]
  set viesti ${1-end}
  puts $file "$0:$hand:$viesti:[unixtime]:$chan"
  close $file
  putnotc $nick "Viesti tallessa. Viesti l‰hetet‰‰n kun nick ($0) tunnistetaan"
  return 1
 } 
}
proc viesti:msg {nick host hand text} {
 global note
 if {$hand=="*"} {putnotc $nick "neither enemy, nor friend"; return 0}
 if {$text==""} {putnotc $nick "!viesti <kenelle> <viesti>"; return 0}
 if {[llength [split $text]]==1} {putnotc $nick !viesti <kenelle> <viesti>"; return 0}
 set 0 [lindex [split $text] 0]
 set fix0 [string range $0 0 8]
 set 1-end [lrange [split $text] 1 end]
 if {$fix0=="$nick"} {putmsg $nick "hehe :)"; return 0}
 if {[hand2nick $fix0]=="$nick"} {putmsg $nick "hehe :)"; return 0}
 if {[validuser $fix0]} {

  # Handle viesti

  set file [open $note(tiedosto) a]
  set viesti ${1-end}
  puts $file "$fix0:$hand:$viesti:[unixtime]:privaatti"
  close $file
  putnotc $nick "Viesti tallessa. Viesti l‰hetet‰‰n kun handle ($fix0) tunnistetaan"
  return 1
 } else {

  # Nick viesti

  set file [open $note(tiedosto) a]
  set viesti ${1-end}
  puts $file "$0:$hand:$viesti:[unixtime]:privaatti"
  close $file
  putnotc $nick "Viesti tallessa. Viesti l‰hetet‰‰n kun nick ($0) tunnistetaan"
  return 1
 }
}
