set arena(kannut) {#do2 #sme05l #dev-tcl}
set arena(urleka) {http://dpmaster.deathmask.net/?game=openarena&server=}
set arena(urlvika) {&sort=players&nocolors=&hiderules=yes}
set arena(servut) {
 "ncore 87.244.211.180:27961"
 "viles 68.9.250.226:27960"
}

bind pub - !arena arena:core

proc arena:core {nick host hand chan text} {
 global arena
 set g 0
 if {[lsearch -exact "$arena(kannut)" [strlwr $chan]]<0} {return 0}
 if {$text==""} {putmsg $chan "Seuraan kahta servua : 'ncore' ja 'viles ctf'"; return 0}
 set g [arena:onservu $text]
 if {$g!=0} {
  set url $arena(urleka)
  append url $g
  append url $arena(urlvika)
  set raw [getsource $url]
  putlog $url
  if {![string is digit $g]} {
   set x 0
   set ping 0
   set map 0
   set bot 0
   set pelaajat 0
   set _pelaajat {}
   regsub -all -- {\<(.*?)>} [split $raw \n] "" kraw
   foreach i $kraw {
    #putlog [split $i \t]
    incr x
    switch $x {
     24 {
      set pelaajat [lindex [split $i \t] 2]; set map [lindex [split $i \t] 3]
      putlog "[split $i \t]"
      continue
     }
     default {
      if {$x<=26} {continue}
      set f [string map {\t ""} $i]
      if {$f==""} {break}
      putlog $i
      set i [string map {" " ""} $i]
      set nimi [lindex [split $i] 2]
      regsub -all -- {\&..;} $nimi "" nimi 
      set frags [lindex [split $i] 1]
      set kping [lindex [split $i] 0]
      if {$kping=="0ms"} {incr bot; lappend _pelaajat "(B)$nimi\($frags\)"} {lappend _pelaajat "$nimi\($frags\)"}
      continue
     }
    }
   }
   if {$bot} {
    putmsg $chan "($text) : Map \[$map] : Pelaajat \[$pelaajat]($bot bottia) : [join $_pelaajat] :"
    return 1
   } else {
    putmsg $chan "($text) : Map \[$map] : Pelaajat \[$pelaajat] : [join $_pelaajat] :"
    return 1
   }
  } else {putmsg $chan "Timeout tai muu error, yritä myöhemmin uudestaan ($raw)"; return 0}
 } else {putmsg $chan "En tarkkaile servua..."; return 0}
 return 0
}
proc arena:onservu {servu} {
 global arena
 set servu [strlwr $servu]
 set found 0
 foreach i $arena(servut) {
  set check [lindex [split $i] 0]
  putlog "$check <> $servu"
  if {$check==$servu} {return "[lindex $i end]"}
 }
 return 0
}
