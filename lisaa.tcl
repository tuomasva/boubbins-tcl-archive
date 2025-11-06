set sp(tiedosto) "db/slista.txt"

bind msg - !lisää sp:lisaa
bind msg - sanapeli sp:helpp

proc sp:helpp {nick host hand text} {
 putmsg $nick "!lisää <sana>::<jokin vihje>"
 putmsg $nick "esimerkiksi: !lisää tupakka::nikotiinia sisältävä pötkö"
 putmsg $nick "parhaiten auttanut palkitaan. (lisäykset rekisteröidään)"
 putmsg $nick "kirjoita komennot tähän privaatti chat-ikkunaan"
 return 1
}
proc sp:lisaa {nick host hand text} {
 global sp
 if {$hand==""||$hand=="*"} {putmsg $nick "En tunne sinua, kirjoita !reg $sp(kanava) kanavalla"; return 0}
 if {$sp(on)==1} {putmsg $nick "Odota että pelin on ohi, lisää vasta sen jälkeen"; return 0}
 if {[llength $text]<=1} {putmsg $nick "annan myös sanan merkitys -> !lisää auto::tässä on neljä pyörää"; return 0}
 if {![string match *::* [lindex [split $text] 0]]} {putmsg $nick "Erota merkitys sanasta :: merkeillä -> !lisää auto::tässä on neljä pyörää"; return 0}
 if {[sp:onjodb $text]} {putmsg $nick "sana on jo lisätty, keksi uusi"; return 0}
 set file [open $sp(tiedosto) a]
 puts $file $text
 close $file
 lappend sp(sanalista) [lindex [split $text :] 0]
 set k [getuser $hand xtra sanat]
 if {$k==""} {
  set k 1
 } else { incr k }
 setuser $hand xtra sanat $k
 putmsg $nick "[lindex [split $text ::] 0] lisätty. Kiitos, olet lisännyt jo $k sanaa."
 return 1
}

proc sp:onjodb {sana} {
 global sp
 if {![info exists sp(sanalista)]} {
  set sp(sanalista) {}
  set file [open $sp(tiedosto) r]
  set data [read -nonewline $file]
  close $file
  foreach i [split $data \n] {
   lappend sp(sanalista) [lindex [split $i :] 0]
  }
 }
 if {[lsearch $sp(sanalista) [lindex [split $text :] 0]]>=0} {return 1} {return 0}
}
