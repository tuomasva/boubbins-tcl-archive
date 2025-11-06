###
#
# TODO:	
#
# 1. poista turhat sanat	Done	   
# 2. improvement vika kierros	Done
# 3. top10			Done
# 4. rivit			Done			
# 5. julkasu
# 6. addword
# 7. help
# 8. kaksi kirjainta		Done
# 9. improvements to text
#
#
#######################################################################

set sp(kanava) {#suomi}
set sp(tiedosto) {/home/boubbin/mieshuara/sanalista.txt}
set sp(pisteet) {pisteet.txt}
set sp(parannetturandom) {}

if {![info exists sp(on)]} {set sp(on) 0}
set sp(triggeriliput) "hp|-"

bind pub $::sp(triggeriliput) !sanapeli sp:aloitus
bind pub $::sp(triggeriliput) !sanahelp sp:help
bind pub $::sp(triggeriliput) !top10 sp:pisteet
bind pub -|- !sijoitus sp:sijoitus
bind pub - !reg sp:reg

proc sp:aloitus {nick host hand chan text} {
 global sp

 if {[strlwr $chan]!=$::sp(kanava)} {putmsg $chan "$nick sanapeliä voi pelata kanavalla $sp(kanava)"; return 0}
 if {$sp(on)} {putnotc $nick "Hei, yksi sana kerrallaan."; return 0}
 if {[llength $text]!=1} {putnotc $nick "Anna kierrosten lukumäärä 5-100"; return 0}
 if {!($text<=100&&$text>=5)} {putnotc $nick "Anaa kierrosten lukumäärä 5-100"; return 0}
 unset sp(kierrokset)
 set sp(kierrokset) "$text"
 lataa:sp:tietokanta
 set sp(on) {1}

 set kesto "[expr ((30*$text)+($text*7))/60]min"
 putmsg $chan "Sanapeli alkaa (10) sekunnin kuluttua! Aloittaja ($nick). Kierroksia ($text) (arvioitu kesto $kesto)"
 set sp(unixtime) [unixtime]
 set sp(oikea) 0
 set sp(aika) 0
 set sp(infot) 0
 set sp(rivit) 0
 utimer 10 sp:kierros
 return 1
}

proc sp:kierros {} {
 global sp
 if {!$sp(on)} {putlog "Sanapeli: Kierros käynnistyi sanapelin ollessa pois päältä."; return 0}
 if {[info exists sp(kierros)]} {incr sp(kierros)} else {set sp(kierros) 1}
 if {$sp(kierros)==$sp(kierrokset)} {putmsg $sp(kanava) "Viimeinen kierros! [haekannustus]"}
 set all $sp(parannetturandom)
 set sanaraw [sp:haesana]
 set sp(sana) [lindex [split $sanaraw :] 0]
 set sp(info) [lrange [split $sanaraw :] 2 end]
 if {$sp(sana)==""||$sp(info)==""} { 
  putmsg $sp(kanava) "sanapeli error : (111) : välitä tämä viesti ylläpitäjälle."
  set sp(on) 0; set sp(kierros) 0
  return 0
 } else {
  set sekoitettu [strlwr [sekoita $sp(sana)]]
  set sp(arvausaika) [clock clicks]
  set sp(kierrosajastin) [utimer 60 sp:kierrosaika]
  set sp(vihjeajastin) [utimer 45 sp:vihjeaika]
  set sp(ekakirjain) [utimer 15 sp:ekakirjain]
  set sp(tokakirjain) [utimer 30 sp:tokakirjain]
  putmsg $sp(kanava) "Selvitä ->\002 $sekoitettu\002"
  bind pubm - "$sp(kanava) $sp(sana)" sp:oikeavastaus
  bind pubm - "$sp(kanava) *" sp:rivit
 }
} 
proc sp:oikeavastaus {nick host hand chan text} {
 global sp rivit pisteet
 unbind pubm - "$sp(kanava) *" sp:rivit
 unbind pubm - "$sp(kanava) $sp(sana)" sp:oikeavastaus
 catch "killutimer $sp(kierrosajastin)"
 catch "killutimer $sp(vihjeajastin)"
 catch "killutimer $sp(tokakirjain)"
 catch "killutimer $sp(ekakirjain)"
 incr sp(rivit)
 if {![info exists pisteet($hand)]} {set pisteet($hand) 1} else {incr pisteet($hand) }
 if {![info exists rivit($hand)]} {set rivit($hand) 1} else { incr rivit($hand) }
 set aika [expr ([clock clicks]-$sp(arvausaika))/1000000.0]
 set aika [string range $aika 0 end-5]
 if {$sp(kierros)==$sp(kierrokset)} {
  putmsg $sp(kanava) "\\o/ $nick [haeoikea]! Aikaa kului ($aika) sekunttia!"
  incr sp(oikea)
  kerro:pisteet
  return 1
 } else {
  utimer 13 sp:kierros
  putmsg $sp(kanava) "\\o/ $nick [haeoikea]! Aikaa kului ($aika) sekunttia! [haekehu]"
  incr sp(oikea)
 }
 if {$sp(kierros)==$sp(kierrokset)} {kerro:pisteet}
 return 1
}
proc sp:kierrosaika {} {
 global sp
 unbind pubm - "$sp(kanava) *" sp:rivit
 unbind pubm - "$sp(kanava) $sp(sana)" sp:oikeavastaus
 putmsg $sp(kanava) "Kukaan ei arvannut, [haediss]. Oikea sana oli\002 $sp(sana)\002.."
 if {$sp(kierros)==$sp(kierrokset)} {kerro:pisteet}
 utimer 11 sp:kierros
 incr sp(aika)
 return 1
}
proc sp:vihjeaika {} {
 global sp
 incr sp(infot)
 putmsg $sp(kanava) "Vihje: [join $sp(info)]"
}
proc kerro:pisteet {} {
 global sp rivit pisteet
 set rivittop10 {}
 set pisteettop10 {}
 foreach i [array names rivit] {
  lappend rivittop10 "[list $rivit($i) $i]"
 }
 foreach i [array names pisteet] {
  lappend pisteettop10 "[list $pisteet($i) $i]"
 }
 set rivittop10 [lsort -decreasing -integer -index 0 $rivittop10]
 set pisteettop10 [lsort -decreasing -integer -index 0 $pisteettop10]
 set vt [lindex $pisteettop10 0]
 set vt2 [lindex $pisteettop10 1]
 set rt [lindex $rivittop10 0]
 set rt2 [lindex $rivittop10 1]
 set tot [expr ([unixtime]-$sp(unixtime))/60]

 set voittaja [lindex [split $vt] 1]([lindex [split $vt] 0])
 set toinen [lindex [split $vt2] 1]([lindex [split $vt2] 0])

 set riviv [lindex [split $rt] 1]([lindex [split $rt] 0])
 set rivik [lindex [split $rt2] 1]([lindex [split $rt2] 0])

 if {$toinen==""} { set toinen "<ei pelaajaa>"}
 if {$rivik==""} { set tivik "<ei pelaajaa>"}

 putmsg $sp(kanava) "Peli päättyi! $sp(kierrokset) kierrosta pelattiin, aikaa kului ($tot) minuuttia"
 putmsg $sp(kanava) "Voittaja \\o/ $voittaja \\o/, toisena $toinen. Eniten arvauksia $riviv, toisena $rivik."
 putmsg $sp(kanava) "Oikeat vastaukset $sp(oikea)kpl :: Arvauksia $sp(rivit)kpl :: Aika loppui $sp(aika) kertaa :: Vihjeet $sp(infot)kpl."
 sp:talleta:pisteet
 set sp(on) 0
 set sp(kierros) 0
 set sp(oikea) 0
 set sp(aika) 0
 set sp(infot) 0
 set sp(rivit) 0
 array unset rivit *
 array unset pisteet *
 return 1
}
proc sp:rivit {nick host hand chan text} {
 global sp rivit
 if {[llength $text]==1&&[strlwr $text]!="$sp(sana)"} {
  if {[info exists rivit($hand)]} {
   incr rivit($hand)
  } else { 
   set rivit($hand) 1
  }
  incr sp(rivit)
 } else {return 0}
}

proc sp:pisteet {nick host hand chan text} {
 global sp
 if {![file exists $sp(pisteet)]} {putmsg $sp(kanava) "ei tallennettuja pisteitä."; return 0}
 set file [open $sp(pisteet) r]
 set data [read -nonewline $file]
 set top10 [lsort -decreasing -integer -index 0 [split $data \n]]
 putlog "$top10"
 set k 0
 set top10oikea {}
 foreach i [lrange $top10 0 9] {
  incr k
  lappend top10oikea "$k. [lindex $i 1]([lindex $i 0])"
 }
 putmsg $sp(kanava) "Top10(pisteet) :: [join $top10oikea]"
 return 0
}
proc sp:sijoitus {nick host hand chan text} {
 global sp
 if {![file exists $sp(pisteet)]} {putmsg $sp(kanava) "ei tallennettuja sijoituksia."; return 0}
 set file [open $sp(pisteet) r]
 set data [read -nonewline $file]
 set top10 [lsort -decreasing -integer -index 0 [split $data \n]]
 set k 0
 set top10oikea {}
 foreach i $top10 {
  incr k
  lappend top10oikea "$k. [lindex $i 1]([lindex $i 0])"
 }
 foreach i $top10oikea {
  if {[lsearch [lindex [split $i (] 0] $hand]==1} {set sijoitus [lindex $i 0]; break}
 } 
 if {![info exists sijoitus]} {putmsg $chan "$nick: Ei sijoitustietoja"; return 0}
 putmsg $sp(kanava) "$nick ($hand) on sijalla [string map {. ""} $sijoitus]/[llength $top10]"
 return 0
}
proc haeoikea {} {
 global sp
 set k [rand 10]
 set oikea {
  "oikein!"
  "cool!"
  "tulessa!"
  "liekeissä!"
  "on fire"
  "hyvä"
  "gj"
  "nice"
  "kewl"
  "hieno homma"
 }
 if {[info exists sp(lastoikea)]} {
  while {[lindex $oikea $k]=="$sp(lastoikea)"} {set k [rand 10]}
 }
 set sp(lastoikea) [lindex $oikea $k]
 return "$sp(lastoikea)"
}
proc haekehu {} {
 global sp
 set k [rand 10]
 set oikea {
  "seuraava on sun"
  "vielä tarkkana"
  "jätkä ownaa"
  "voittamatonta"
  "vie seuraavakin"
  "näin se homma menee"
  "pakko olla tkk :lla"
  "who's your daddy?"
  "spank the monkey!"
  "näytä miten se tehää"
 }
 if {[info exists sp(lastkehu)]} {
  while {[lindex $oikea $k]=="$sp(lastkehu)"} {set k [rand 10]}
 }
 set sp(lastkehu) [lindex $oikea $k]
 return "$sp(lastkehu)"
 
}
proc haekannustus {} {
 global sp
 set k [rand 10]
 set oikea {
  "Nyt kaikki peliin!"
  "Kuka on paras?"
  "Paras voittakoon"
  "Huonoin hävitköön"
  "Kuka kehtaa hävitä?"
  "Juuri sinä olet paras"
  "Meneekö !top10 uusiksi?"
  "Kuka on liekeissä?"
  "Kuka on jäisin?"
  "Let's begin"
 }
 if {[info exists sp(lastkan)]} {
  while {[lindex $oikea $k]=="$sp(lastkan)"} {set k [rand 10]}
 }
 set sp(lastkan) [lindex $oikea $k]
 return "$sp(lastkan)"
}
proc haediss {} {
 global sp
 set k [rand 10]
 set oikea {
  "Surkeeta.."
  "Nyt niskasta kiinni..."
  "Kaikki ihan jäässä"
  "Mä arvasin ton heti!"
  "Huono tuuri."
  "Sivistymättömät, toi oli helppo!"
  "bleh, ens kerral haluun nähä tuloksia!"
  "..."
  "Jäistä hommaa.."
  "EI NÄIN!"
 }
 if {[info exists sp(lastdiss)]} {
  while {[lindex $oikea $k]=="$sp(lastdiss)"} {putlog "$k";set k [rand 10]}
 }
 set sp(lastdiss) [lindex $oikea $k]
 return "$sp(lastdiss)"
}

proc sp:reg {nick host hand chan text} {
 global sp
 if {[nick2hand $nick]==""||[nick2hand $nick]=="*"} {
  if {[nick2hand $nick]=="*"} {
   if {![validuser $nick]} {adduser $nick}
   addhost $nick [maskhost [getchanhost $nick]]
   putnotc $nick "Olet rekisteröity, ja voit pelata nyt sanapeliä."
   return 1
  } else {
   adduser $nick [maskhost [getchanhost $nick]]
   putnotc $nick "Olet rekisteröity, ja voit pelata nyt sanapeliä."
   return 1
  }
 } elseif {$host!=""} {putnotc $nick "Tunnen sinut jo nimellä $hand";
  return 0
 } else {return 0}
}
proc sekoita {sana} {
 
 set i [string length $sana]
 set poimitaan $sana
 set sekoitettu {}
 set o 0
 while {$o<$i} {
  incr o
  set kirjain [rand [string length $poimitaan]]
  append sekoitettu [string range $poimitaan $kirjain $kirjain]
  set poimitaan [string replace $poimitaan $kirjain $kirjain ""]
 }
 return $sekoitettu
}
proc sp:haesana {} {
 global sp
 set pituus [expr [rand [llength [split $sp(sanat) \n]]+1]]
 set rawsan [lindex [split $sp(sanat) \n] $pituus] 
 set ggg [rand $pituus]
 while {[lsearch $sp(parannetturandom) [lindex [split $rawsan :] 0]]>=0} {
  if {[info exists ggg]} {
   if {"$ggg"==[rand $pituus]} {set ggg [rand $pituus +1]}
  }
  set rawsan [lindex [split $sp(sanat) \n] [rand $pituus]]
 }
 set rawsana [lindex [split $rawsan :] 0]
 lappend sp(parannetturandom) $rawsana
 return $rawsan
}
proc lataa:sp:tietokanta {} {
 global sp
 set file [open $sp(tiedosto) r]
 set sp(sanat) [read -nonewline $file]
 putlog "Sanapeli : tietokanta ladattu"
 return 1
}
proc sp:ekakirjain {} {
 global sp
 set pituus [string length $sp(sana)]
 set lyhyys [expr $pituus - 1]
 set kirjain [strupr [string index $sp(sana) 0]]
 if {$pituus<=3} { killutimer $sp(tokakirjain)}
 putmsg $sp(kanava) "Eka kirjain: \002$kirjain\002[string repeat * $lyhyys]"
 return 1
}
proc sp:tokakirjain {} {
 global sp
 set pituus [string length $sp(sana)]
 set lyhyys [expr $pituus - 2]
 set kirjain [strupr [string index $sp(sana) 0]][string index $sp(sana) 1]
 putmsg $sp(kanava) "Kaksi kirjainta: \002$kirjain\002[string repeat * $lyhyys]"
 return 1
}
proc sp:talleta:pisteet {} {
 global sp pisteet
 if {[file exists $sp(pisteet)]} {
  set file2 [open $sp(pisteet) r]
  set data [read -nonewline $file2]
  close $file2
  file delete $sp(pisteet)
  set file [open "temp.sp.file.db" a+]
  foreach i [split $data \n] {
   set hand [lindex [split $i] 1]
   if {[info exists pisteet($hand)]} {
    set poang [lindex [split $i] 0]
    puts $file "[expr $pisteet($hand)+$poang] $hand"
    set pisteet($hand) "ei"
   }
  }
  foreach i [array names pisteet] {
   if {$pisteet($i)=="ei"} {
    continue
   } else {
    puts $file "$pisteet($i) $i"
   }
  } 
  close $file
  file rename "temp.sp.file.db" $sp(pisteet)
 } else {
  set file [open $sp(pisteet) a]
  foreach i [array names pisteet] {
   puts $file "$pisteet($i) $i"  
  }
  close $file
 }
}
