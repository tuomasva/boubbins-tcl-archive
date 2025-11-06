#########################################################
#
# Sanapeli v2.2
#
########################################################
#
#
# Author:
#	  ((
#			boubbin
#	  ((
#
#
#
#
# Contact: 
#	  ((
#         		net.daug [at] boubbin
#			#tcl.fi @ QuakeNet
#			#tcl    @ QuakeNet
#         ((
#
#
#
#
# Info:
#	  ((
#			Add words to database in format word::description
#			for ex. auto::has four wheels
#			
#			Then bot gets the words from database and randomizes the order
#			of the letters (scabble). And /msg's the scrabbled word to channel, so
#			users can guess the "actual" word.
#	  ((
#
#
# 
# Properties:
#	  ((
#			Bot will collect stats from:
#				- guess-times, correct guesses, playtimes, speed and ranking
#			Add words on the fly:
#				- when game is not "on", users can add words to database
#			Reporting of foul words, ands removing them:
#			        - users can report "foul" or badwords, and those words are appended to a list.
#				- channel operators can remove words from the list
#				- channel operators can remove words from the database
#				- words that are reported aren't used in the game as long as they are on the reportlist
#			Locking the game:
#				- operatros are able to lock the game for spesific time of minutes
# 	  ((
#
#
#
###
#
# important ##########

set sp(kanava) {#suomi}
set sp(triggeriliput) "-"

# filut ###############

set sp(file-report) "db/slista.bugs.txt"
set sp(tiedostot) "db/slista.txt"
set sp(pisteet) "db/pisteet.txt"
set sp(muuinfo) "db/muuinfo.txt"

# dont touch ##########

set sp(lukko) "0"
set sp(lukkotimer) ""

# end #################

#
#
#
#
###########################################################


if {![info exists sp(on)]} {set sp(on) 0}

bind msg $::sp(triggeriliput) !lisää sp:lisaa
bind msg $::sp(triggeriliput) sanapeli sp:helpp
bind pub $::sp(triggeriliput) !lopeta sp:lopeta
bind pub $::sp(triggeriliput) !korjaa sp:korjaa
bind pub $::sp(triggeriliput) !sanapeli sp:aloitus
bind pub $::sp(triggeriliput) !sanahelp sp:help
bind pub $::sp(triggeriliput) !top10 sp:pisteet
bind pub $::sp(triggeriliput) !sijoitus sp:sijoutus
bind pub $::sp(triggeriliput) !report sp:report
bind pub $::sp(triggeriliput) !unreport sp:unreport
bind pub $::sp(triggeriliput) !place sp:sijoitus
bind pub $::sp(triggeriliput) !sijoitus sp:sijoitus
bind pub - !reg sp:reg

proc sp:aloitus {nick host hand chan text} {
 global sp rivit pisteet sanatt
 if {[strlwr $chan]!=$::sp(kanava)} {putmsg $chan "$nick sanapeliä voi pelata kanavalla $sp(kanava)"; return 0}
 if {$sp(on)} {putnotc $nick "Sanapeli on jo käynnissä (jos näin ei ole => !korjaa)"; return 0}
 if {[lindex [split $text] 0]=="-sanat"} {sp:refdb; putmsg $chan "Lisättyjen sanojen lukumäärä on: ([llength $sp(sanalista)])"; return 0}
 if {$sp(lukko)&&![string match -nocase "*-lock *" $text]} {putnotc $nick "Sanapeli on lukittu. Odota että lukitus poistuu, lisää sillä aikaa sanoja peliin -> \002/msg $::botnick sanapeli"; return 0}
 if {[string match -nocase "*-lock *" $text]||[string match -nocase "*-lukko *" $text]} {sp:lukko "$nick" "$chan" "$text"; return 0}
 if {![botisop $chan]} {putmsg $chan "Minun täytyy olla opattuna, jotta voimme pelata sanapeliä"; return 0}
 if {[llength $text]!=1} {putnotc $nick "Anna kierrosten lukumäärä 2-25"; return 0}
 if {!($text<=25&&$text>=2)} {putnotc $nick "Anaa kierrosten lukumäärä 2-25"; return 0}
 
 set sp(aloitusaika) "[unixtime]"
 set sp(kierrokset) "$text"
 set sp(aloittaja) "$nick"
 set sp(kierros) 0
 set sp(on) {1}

 set kesto "[expr (((30*$text)+($text*7))/60)/2]min"
 putmsg $chan "Sanapeli alkaa 10 sekunnin kuluttua! Aloittaja $nick, kierroksia $text (arvioitu kesto $kesto)"
 pushmode $chan "-c"
 if {[info exists rivit]} {array unset rivit}
 if {[info exists pisteet]} {array unset pisteet}
 set sp(korjaajat) {}
 set sanatt {}
 set sp(korjaajatnumero) 0
 set sp(oikein) 0
 set sp(aika) 0
 set sp(info) 0
 set sp(rivit) 0
 set sp(kierrosajastin) [utimer 10 sp:kierros]
 return 1
}
proc sp:onjoreport {sana} {
 global sp
 set raw ""
 set x 0
 set g 0
 if {$sana=="-l"||$sana=="-list"} {set x 1; set g ""}
 if {[file exists $sp(report-file)]} {
  set file [open $sp(file-report) r]
  set raw [read -nonewline $file]
  close $file
 } else {return 0}
 foreach i [split $raw \n] {
  set saatu [lindex [split $i :] 0]
  if {$x} {lappend g [lindex [split $i :] 0]; set i "0"}
  if {$sana==$saatu} {
   return "$i"
  } else {continue}
 }
 return $g
}
proc sp:poistasana {sana} {
 global sp
 set file1 [open $sp(tiedosto) r]
 set file2 [open $sp(tiedosto).backup w]
 set file3 [open $sp(tiedosto).BACKUP.[date] w]
 set raw [read -nonewline $file1]
 puts $file3 $raw
 close $file3
 close $file1
 set a 0
 set s 0
 foreach i [split $raw \n] {set sanadb [lindex [split $i :] 0]; if {[strlwr $sana]==[strlwr $sanadb]} {set a 1; continue} {puts $file2 [strlwr $i]} }
 close $file2
 file delete $sp(tiedosto)
 file rename $sp(tiedosto).backup $sp(tiedosto)
 if {[sp:onjoreport $sana]!=0} {
  set file1 [open $sp(file-report) r]
  set file2 [open $sp(file-report).backup w]
  set raw [read -nonewline $file1]
  close $file1
  foreach i [split $raw \n] {set sanadb [lindex [split $i :] 0];  if {[strlwr $sana]==[strlwr $sanadb]} {set s 1; continue} {puts $file2 [strlwr $i]} }
  close $file2
  file delete $sp(file-report)
  file rename $sp(file-report).backup $sp(file-report)
 } else {set s 1}
 if {$a&&$s} {return 1} {putlog "$a&&$s"; return 0}
}
proc sp:unreport {nick host hand chan text} {
 global sp
 if {!([isop $nick $chan]||[iso $nick $chan])} {return 0}
 if {[sp:onjoreport $text]==0} {putnotc $nick "Sanaa ($text) ei ole lisätty"; return }
 set file1 [open $sp(file-report) r]
 set file2 [open $sp(file-report).backup w]
 set raw [read -nonewline $file1]
 close $file1
 set sana [lindex [split $text] 0]
 foreach i [lsort [split $raw \n]] {set sanadb [lindex [split $i :] 0]; if {[strlwr $sana]==[strlwr $sanadb]} {continue} {puts $file2 $i} }
 close $file2
 file delete $sp(file-report)
 file rename $sp(file-report).backup $sp(file-report)
 putnotc $nick "Sana ($sana) poistettu reportointi listalta"
 return 1
}
proc sp:report {nick host hand chan text} {
 global sp
 set 1 [lindex [split $text] 0]
 if {$1=="-force"||$1=="-f"} {
  set text [lrange [split $text] 1 end]
 } elseif {$1=="-list"||$1=="-l"} {
  set g [sp:onjoreport -l]
  if {$g!=0} {
   putmsg $chan ":: Reportoidut sanat ([llength $g]) : [join $g ,] ::"
   return 0
  } else {putmsg $chan "Ei reportoituja sanoja"; return 0}
 } elseif {[lsearch "-p -r -del -remove -rem -poista -delete" $1]!="-1"} {
  if {![isop $nick $chan]&&![iso $nick $chan]} {putnotc $nick "Ei oikeuksia sanojen poistoon"; return 0}
  if {![sp:refdb]} {putnotc $nick "Databasen latauksen yhteydessä tapahtui virhe..."; return 0}
  set sana [lindex [split $text] 1]
  if {![sp:onjodb $sana]} {putnotc $nick "Tuota sanaa ($sana) ei ole lisätty"; return 0}
  if {[sp:poistasana $sana]} {putnotc $nick "Sana poistettu"} {putnotc $nick "Virhe poistatettaessa sanaa..."}
  return 0
 } elseif {$text==""} {putmsg $chan "Anna reportoitava sana"
  return 0
 } elseif {([isop $nick $chan]||[iso $nick $chan])&&($1!="-force")} {
  putnotc $nick "Olet op, voit poistaa sanan suoraan. Jos silti haluat lisätä sanan muiden arvioitavaksi ja ehkä poistettavaksi käytä -force valitsinta"
  return 0
 }
 set sana [lindex [split $text] 0]
 set onjo [sp:onjoreport $sana]
 if {![sp:onjodb $sana]} {putnotc $nick "Sanaa ei ole lisätty peliin"; return 0}
 if {[sp:onjoreport $sana]==0} {
  if {[file exists $sp(report-file)]} {
   set file [open $sp(file-report) a]
   puts $file "$sana:[unixtime]:$nick:$hand"
   close $file
   putnotc $nick "Sana tallessa (en anna sitä pelissä niin kauan kun se on lisättynä)"
   return 1
  } else {
   set file [open $sp(report-file) w]
   puts $file "$sana:[unixtime]:$nick:$hand"
   close $file
   putnotc $nick "Sana tallessa (en anna sitä pelissä niin kauan kun se on lisättynä). loin reportointi tiedoston"
   return 0
  }
 } else {
  if {[isop $nick $chan]||[isop $nick $chan]} {
   set unix [lindex [split $onjo :] 1]
   set nikc [lindex [split $onjo :] 2]
   set hadn [lindex [split $onjo :] 3]
   set aika [duration [expr [unixtime]-$unix]]
   putnotc $nick "Sana on jo lisätty ($aika) sitten, nickin $nikc ($hadn) toimesta. Voit poistaa sanan !report -poista <sana> komennolla"
   return 0
  } else {
   putnotc $nick "Sana on jo reportoitu, odota että operaattori poistaa sen"
   return 0
  }
 }
}
proc sp:lopeta {nick host hand chan text} {
 global sp
 if {$sp(lukko)} {return 0}
 if {$sp(on)==1} {
  if {$nick=="$sp(aloittaja)"} {
   set sp(on) 0
   set sp(kierrokset) 0
   catch {unbind pubm - "$sp(kanava) *" sp:rivit}
   catch {unbind pubm - "$sp(kanava) $sp(sana)" sp:oikeavastaus}
   catch {killutimer $sp(kierrosajastin)}
   catch {killutimer $sp(vihjeajastin)}
   pushmode $sp(kanava) +c
   putmsg $sp(kanava) ":: Peli nollattu aloittajan pyynnöstä ::"; return 0
  } else {putnotc $nick "Ainoastaan pelin aloittaja voi lopettaa pelin ($sp(aloittaja))";return 0}
 } else {putnotc $nick "sanapeli ei ole päällä ;)"; return 0}
}
proc sp:kierros {} {
 global sp
 if {$sp(lukko)} {return 0}
 if {!$sp(on)} {putlog "Sanapeli: Kierros käynnistyi sanapelin ollessa pois päältä."; return 0}
 if {[info exists sp(kierros)]} {incr sp(kierros)} else {set sp(kierros) 1}
 if {$sp(kierros)==$sp(kierrokset)} {putmsg $sp(kanava) "Viimeinen kierros! [sp:haekannustus]"}
 set sanaraw [sp:haesana]
 set sp(sana) [lindex [split $sanaraw :] 0]
 set sp(vihje) [lrange [split $sanaraw :] 2 end]
 set sana $sp(sana); set info $sp(info);
 if {$sana==""||$info==""} {
  putmsg $sp(kanava) "sanapeli error : (111) : välitä tämä viesti ylläpitäjälle."
  set sp(on) 0; set sp(kierros) 0
  return 0
 } else {
  set sekoitettu [strlwr [sekoita $sp(sana)]]
  putquick "PRIVMSG $sp(kanava) :\[?] ($sp(kierros)/$sp(kierrokset)) Selvitä -> \002$sekoitettu\002"
  set sp(ctime) [clock clicks]
  bind pubm - "$sp(kanava) $sana" sp:oikeavastaus
  bind pubm - "$sp(kanava) *" sp:rivit
  set sp(kierrosajastin) [utimer 40 sp:kierrosaika]
  set sp(vihjeajastin) [utimer 15 sp:vihjeaika] 
 }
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
 if {[strlwr $sana]=="[strlwr $sekoitettu]"} {putlog "Sekoitus palautti sanan itsessään";sekoita $sana}
 return $sekoitettu
}
proc sp:pisteetnosto {nick hand} {
 global sp
 if {[file exists $sp(pisteet)]} {
  set file [open $sp(pisteet) r]
  set data [read -nonewline $file]
  close $file
  file delete $sp(pisteet)
  set file [open $sp(pisteet) a]
  set k 0
  foreach i [split $data \n] {
   if {[lindex [split $i] 1]=="$hand"} {puts $file "[expr [lindex [split $i] 0]+1] $hand"; set k 1} else {puts $file $i}
  }
  if {$k==0} {puts $file "1 $hand"}
 } else {
  set file [open $sp(pisteet) a]
  puts $file "1 $hand"
 }
 close $file
}

proc sp:oikeavastaus {nick host hand chan text} {
 global sp rivit pisteet
 if {$hand=="*"||$hand==""} {sp:reg "$nick" "$host" "$hand" "$chan" "$text"}
 unbind pubm - "$sp(kanava) *" sp:rivit
 unbind pubm - "$sp(kanava) $sp(sana)" sp:oikeavastaus
 catch "killutimer $sp(kierrosajastin)"
 catch "killutimer $sp(vihjeajastin)"
 set kulunut "[expr ([clock clicks]-($sp(ctime))) / 1000000.0]"
 if {[string match *.* $kulunut]} {set kulunut [lindex [split $kulunut .] 0].[string range [lindex [split $kulunut .] end] 0 1]} 
 putmsg $sp(kanava) "\[!!] ($sp(sana)) $nick [sp:haeoikea] :: Aikaa kului ($kulunut\s)! [sp:haekehu]"
 sp:pisteetnosto "$nick" "$hand"
 incr sp(oikein)
 if {![info exists pisteet($hand)]} {set pisteet($hand) 1} else {incr pisteet($hand) }
 #if {![info exists rivit($hand)]} {set rivit($hand) 1} else { incr rivit($hand) }
 if {$sp(kierros)==$sp(kierrokset)} {sp:kerropisteet} {set sp(kierrosajastin) [utimer 10 sp:kierros]}
 return 1
}
proc sp:kierrosaika {} {
 global sp
 unbind pubm - "$sp(kanava) *" sp:rivit
 unbind pubm - "$sp(kanava) $sp(sana)" sp:oikeavastaus
 putmsg $sp(kanava) "\[!] Kukaan ei arvannut, [sp:haediss] oikea sana oli ($sp(sana))"
 incr sp(aika)
 if {$sp(kierros)==$sp(kierrokset)} {sp:kerropisteet} {set sp(kierrosajastin) [utimer 6 sp:kierros]}
}
proc sp:vihjeaika {} {
 global sp
 incr sp(info)
 putmsg $sp(kanava) "\[!] [join $sp(vihje)]"
}
proc sp:kerropisteet {} {
 global sp rivit pisteet
 set sp(peliaika) [expr [unixtime] - $sp(aloitusaika)]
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
 if {$rivittop10==""&&$pisteettop10==""} {
  putmsg $sp(kanava) "\[!] Pelistä ei saatu minkäänlaisia tuloksia"
  set sp(on) 0
  set sp(kierros) 0
  return 1
 } else {
  set voittaja [lindex [split [lindex $pisteettop10 0]] 1]([lindex [split [lindex $pisteettop10 0]] 0])
  set toinen [lindex [split [lindex $pisteettop10 1]] 1]([lindex [split [lindex $pisteettop10 1]] 0])
  set r1viv  [lindex [split [lindex $rivittop10 0]] 1]([lindex [split [lindex $rivittop10 0]] 0])
  set r1vit [lindex [split [lindex $rivittop10 1]] 1]([lindex [split [lindex $rivittop10 1]] 0])
 }
 if {$voittaja=="()"} {set voittaja "(ei kukaan)"}
 if {$toinen=="()"} {set toinen "(ei kukaan)"}
 if {$r1viv=="()"} {set r1viv "(ei kukaan)"}
 if {$r1vit=="()"} {set r1vit "(ei kukaan)"}
 putmsg $sp(kanava) "\[!] Peli päättyi! $sp(kierrokset) kierrosta pelattiin, tuloksia:"
 putmsg $sp(kanava) "\[!] Voittaja \\o/ $voittaja \\o/, toisena $toinen. Eniten arvauksia $r1viv, toisena $r1vit."
 putmsg $sp(kanava) "\[!] Oikeat vastaukset $sp(oikein)kpl :: Arvauksia $sp(rivit)kpl :: Aika loppui $sp(aika) kertaa :: Vihjeet $sp(info)kpl."
 putmsg $sp(kanava) "\[?] Kehitä sanapeliä lisäämällä sanoja => /msg $::botnick sanapeli"
 pushmode $sp(kanava) "+c"
 set sp(on) 0
 set sp(kierros) 0
 #if {[sp:talletamuut $sp(kierrokset) $sp(peliaika) $sp(aika) $sp(info) $sp(oikein) $rivittop10 $voittaja $toinen $r1viv $r1vit]!=1} {
 # putlog "SANAPELI: sp:talletamuut error. Unknown, vitun pitkä komento ei palautti 1:"
 # putlog "-"
 # putlog "(1)kierrokset (2)kesto (3)aikaloppui (4)annetutvihjeet (5)oikeat (6)arvaukset (7)voittaja (8)toinen (9)rivivoittaja (10)rivitoinen"
 # putlog "@"
 # putlog "(1)$sp(kierrokset) (2)$sp(peliaika) (3)$sp(aika) (4)$sp(info) (5)$sp(oikein) (6)$rivittop10 (7)$voittaja (8)$toinen (9)$r1viv (10)$r1vit"
 # putlog "-"
 #}
 return 1
}
proc sp:talletamuut {kierrokset kesto aikaloppui annetutvihjeet oikeat arvaukset voittaja toinen rivivoittaja rivitoinen} {
 global sp
 set tiedot "$kierrokset $kesto $aikaloppui $annetutvihjeet $oikeat $arvaukset $voittaja $toinen $rivivoittaja $rivitoinen"
 set file ""
 set delrename 0
 set file2 [open $sp(muuinfo).edit w]
 if {[file exists $sp(muuinfo)]} {
  set file1 [open $sp(muuinfo) r]
  set file3 [open $sp(muuinfo).BACKUP w]
  set raw [read -nonewline $file1]
  close $file1
  puts $file3 $raw
  close $file3
  set file $file2
  set delrename 1
  set tiedotnumerot [sp:teenumerokorotukset [lrange [split $raw \n] 0 5] [lrange [split $tiedot] 0 5]]
  set tiedothandlet [sp:teehandlekorotukset [lrange [split $raw \n] 7 end] [lrange [split $tiedot] 6 end]]
  puts $file [join $tiedotnumerot \n]
  puts $file ":"
  puts $file [join $tiedothandlet \n]
  close $file
 } else {
  set file1 [open $sp(muuinfo) w]
  close $file2
  set file $file1
  puts $file [join [lrange [split $tiedot] 0 5] \n]
  puts $file ":"
  puts $file "1 $voittaja"
  puts $file "1 $toinen"
  puts $file "1 $rivivoittaja"
  puts $file "1 $rivitoinen"
  close $file
 }
 if {$delrename} {
  file delete $sp(muuinfo)
  file rename $sp(muuinfo).edit $sp(muuinfo)
  return 1
 }
 return 1
}
proc sp:teehandlekorotukset {originaali nosto} {
 set tulos ""
 foreach i $originaali {
  set handle [lindex [split $i] end]
  if {[lsearch $nosto $handle]=="-1"} {
   putlog "ei tullu pojoi $handle :lle, isketää filuu..."
   lappend tulos $i
   continue
  } else {
   putlog "Wanhaa kauraa $i"
   set arvo [lindex [split $i] 0]
   incr arvo
   lappend tulos "$arvo $handle"
   continue
  }
 }
 foreach i $nosto {
  putlog "$i <> [join [strlwr $tulos]]"
  putlog "[lsearch [join [strlwr $tulos]] [strlwr $i]]"
  if {[lsearch [join [strlwr $tulos]] [strlwr $i]]=="-1"} {lappend tulos "1 $i"} {continue}
 }
 return $tulos
}
proc sp:teenumerokorotukset {originaali nosto} {
 set x 0
 set tulos ""
 foreach i $originaali {
  set tmp [expr $i+[lindex [split $nosto] $x]]
  lappend tulos $tmp
  incr x
 }
 return $tulos
}
proc sp:rivit {nick host hand chan text} {
 global sp rivit
 if {[lsearch "lol :) :P ;) :P :D ;D :/ ;/ ^^ just hmm justjoo" $text]!="-1"} {return 0}
 if {[llength $text]==1} {
  if {[info exists rivit($hand)]} {incr rivit($hand)} {set rivit($hand) 1}
  if {[info exists sp(rivit)]} {incr sp(rivit)} {set sp(rivit) 1}
 } else {return 0}
}

proc sp:pisteet {nick host hand chan text} {
 global sp
 if {![string match -nocase $chan $sp(kanava)]} {return 0}
 if {![file exists $sp(pisteet)]} {putmsg $sp(kanava) "ei tallennettuja pisteitä."; return 0}
 set file [open $sp(pisteet) r]
 set data [read -nonewline $file]
 set top10 [lsort -decreasing -integer -index 0 [split $data \n]]
 set k 0
 set top10oikea {}
 foreach i [lrange $top10 0 9] {
  incr k
  lappend top10oikea "$k. [lindex $i 1]([lindex $i 0])"
 }
 putmsg $sp(kanava) "Top10(pisteet)@Sanapeli :: [join $top10oikea]"
 return 0
}
proc sp:sijoitus {nick host hand chan text} {
 global sp
 if {![file exists $sp(pisteet)]} {putmsg $sp(kanava) "ei tallennettuja sijoituksia."; return 0}
 set file [open $sp(pisteet) r]
 set data [read -nonewline $file]
 close $file
 set top10 [lsort -decreasing -integer -index 0 [split $data \n]]
 set num ""
 set k 0
 set nocon 0
 set last1 ""
 set last2 ""
 set pisteet ""
 if {$text!=""&&![string is digit $text]} {
  if {[onchan $text $chan]} {set hand [nick2hand $text]} {set hand $text}
 } elseif {[string is digit $text]} {
  set num $text
 }
 if {[llength $top10]<$num} {set num [llength $top10]}
 foreach i $top10 {
  set handv [strlwr $hand]
  set iv [strlwr $i]
  if {$nocon} {set last2 $i; break}
  incr k
  if {$num!=""} {
   if {$k==$num} {set hand [lindex $i end]; set pisteet [lindex $i 0]; set nocon 1} {set last1 $i; continue}
  } elseif {[lsearch $iv $handv]!="-1"} {set pisteet [lindex $i 0]; set nocon 1} {set last1 $i; continue}
 }
 if {$pisteet==""} {putmsg $chan "Kyseistä handlea/nickiä ($text) ei löytynyt"; return 0}
 if {$last1==""} {
  set lastnick2 [lindex $last2 1]
  set lastpoints2 [lindex $last2 0]
  putmsg $sp(kanava) "($hand) sijoitus ($k/[llength $top10]) pisteillä ($pisteet) :: Takana ([sp:nohl "$lastnick2" $chan]\[$lastpoints2])"
  return 0
 } elseif {$last2==""} {
  set lastnick1 [lindex $last1 1]
  set lastpoints1 [lindex $last1 0]
  putmsg $sp(kanava) "($hand) sijoitus ($k/[llength $top10]) pisteet ($pisteet) :: Edessä ([sp:nohl "$lastnick1" $chan]\[$lastpoints1])"
  return 0
 } else {
  set lastnick1 [lindex $last1 1]
  set lastpoints1 [lindex $last1 0]
  set lastnick2 [lindex $last2 1]
  set lastpoints2 [lindex $last2 0]
  putmsg $sp(kanava) "($hand) sijoitus ($k/[llength $top10]) pisteet ($pisteet) :: Edessä ([sp:nohl "$lastnick1" $chan]\[$lastpoints1]) : Takana ([sp:nohl "$lastnick2" $chan]\[$lastpoints2])"
  return 0
 }
}
proc sp:haeoikea {} {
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
  "teh best"
  "oikein"
  "got it"
  "fastest"
  "nopein"
 }
 set k [rand [llength $oikea]]
 return "[lindex $oikea $k]"
}
proc sp:haekehu {} {
 set oikea {
  "Toinen vanhemmistasi heteroseksuaali?"
  "Soitin jo palokunnan, oot niin tulessa"
  "(!!)"
  "OW-FUKING-NED"
  "Mä kuorin sun viinirypäleet"
  "Kuka sun faija on?"
  "Oot aito väärennnös"
  "Jumalan lahja sanapelille!"
  "Seuraava on sun"
  "Vielä tarkkana"
  "Jätkä ownaa"
  "Voittamatonta"
  "Vie seuraavakin"
  "Näin se homma menee"
  "Pakko olla tkk :lla"
  "Who's your daddy?"
  "Spank the monkey!"
  "Näytä miten se tehää"
  "Would you like to have a sandwich?"
  "Oot selkeesti saanu tänää, jos et mä annan sulle?"
  "Joutuu nostaa hattuu"
  "Oot parasta mitä mulle on tapahtunu"
  "Melko hyvin, ootko saksalainen?"
  "Melko hyvin, oletko kenties mies?"
  "Aika hyvä, mut mä kyl tiesin ton sanan sua ennen"
  "Miltei paremmin kun minä"
  "Oot pelannu ennenkin?"
 }
 set k [rand [llength $oikea]]
 return "\002[lindex $oikea $k]\002"
}
proc sp:haekannustus {} {
 set oikea {
  "HEI VITTU! Mä oon sentään m0uho, nyt niitä arvauksia!"
  "Kuka on teistä se joka kiertaa kaikki chiksit?"
  "NYT VITTU ALLE 5s!"
  "Yli 3sec on PASKA, HUONO!"
  "Se joka ei arvaa saa kenkää"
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
  "Kenellä menee sanat sekaisin, kuka ei osaa aakkosia?"
  "Kenen yleistieto pettää, kuka on paskin?"
  "GO GO GO !!"
  "Kuka keksii rakkauden?"
  "Kenellä on suurin, ja kenelllä taas pienin.. sananhahmotuskyky"
  "Onnex tää loppuu, oon iha poikki.."
  "Tekis mieli kaljaa"
 }
 set k [rand [llength $oikea]]
 return "[lindex $oikea $k]"
}
proc sp:haediss {} {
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
  "WTF?"
  "OMG!"
  "OoÄmGee???+"
  "Pakanat!"
 }
 set k [rand [llength $oikea]]
 return "[lindex $oikea $k]"
}

proc sp:haesana {} {
 global sp sanatt
 if {![info exists sp(tiedosto]} {
  set file [open $sp(tiedostot) r]
  set sp(raw) [read -nonewline $file]
  close $file
 }
 set k [llength [split $sp(raw) \n]]
 set k "[rand $k]"
 set line [lindex [split $sp(raw) \n] $k]
 set sana [lindex [split $line :] 0]
 if {[info exists sanatt]} {
  while {[lsearch $sanatt $k]!="-1"&&[sp:onjoreport $sana]} {
   putlog "Old, getting new word ($line)"
   set k [llength [split $sp(raw) \n]]
   set k "[rand $k]"
   set line [lindex [split $sp(raw) \n] $k]
   set sana [lindex [split $line :] 0]
  }
  lappend sanatt $k
 } else {
  set sanatt $k 
 }
 return $line
}

proc sp:reg {nick host hand chan text} {
 global sp
 putlog "Joku reggaa -> $nick -> nick2hand: [nick2hand $nick]"
 if {[nick2hand $nick]=="*"} {
  set nickform [string range $nick 0 8]
  if {[validuser $nickform]} {
   addhost $nickform [maskhost [getchanhost $nick]]
   return 1
  } else {
   adduser $nick [maskhost [getchanhost $nick]]
   putnotc $nick "Olet rekisteröity, ja voit pelata nyt sanapeliä."
   return 2
  }
 } elseif {$host!=""} {putnotc $nick "Tunnen sinut jo nimellä $hand";
  return 0
 } else {putlog ":: Ei matchaavaa statementtiä nickille ($nick), ei lisätty, 0"; return 0}
}

proc sp:korjaa {nick host hand chan text} {
 global sp
 if {$sp(lukko)} {return 0}
 if {$sp(on)==0} {putnotc $nick "Sanapeli ei edes ole päällä"; return 0}
 if {[lsearch $sp(korjaajat) $nick]>=0} {putnotc $nick "Olet jo käyttänyt korjaus mahdollisuutesi."; return 0}
 incr sp(korjaajatnumero)
 lappend sp(korjaajat) $nick
 if {$sp(korjaajatnumero)>=4} {
  set sp(on) 0; set sp(kierrokset) 0; set sp(kierros) 0
  set sp(korjaajat) ""
  set sp(korjaajatnumero) ""
  putmsg $chan ":: Sanapeli nollattu :: \$sp(on), \$sp(kierrokset) => 0"
 } else {
  putmsg $sp(kanava) "Sanapelin nollaamiseen tarvitaan viel [expr 4 - $sp(korjaajatnumero)] henkilöä => !korjaa"
  return
 }
 return 0
}
proc sp:help {nick host hand chan text} {
 global sp
 putmsg $nick "Poimin listasta yksinkertaisia sanoja, sekoitan niiden kirjainjärjestyksen täysin."
 putmsg $nick "Tässä sinä tulet kuvioihin, arvaat mikä sana on kysessä."
 putmsg $nick "Älä käytä mitään triggereitä arvaillessasi sanoja, vaan sanot vain sanan kanavalla."
 putmsg $nick "Ennen arvailemista kannattaa kirjautua sanapeliin komennolla '!reg' (kanavalla)"
 return 1
}
proc sp:lukko {nick {chan ""} {text ""}} {
 global sp
 if {$nick=="-poista"&&$sp(lukkotimer)!=""} {
  set sp(lukko) 0
  putmsg $sp(lukottaja) "Sanapeli on taas aktiivinen"
  return 0
 }
 if {($text=="off"||$text=="poista")&&$sp(lukko)} {
  if {[isop $nick $chan]||[iso $nick $chan]} {
   set sp(lukko) 0
   catch {killtimer $sp(lukkotimer)}
   putnotc $nick "Lukko poistettu, lukon asettaja oli $sp(lukottaja)"
   return 0
  } else {return 0}
 }
 if {[isop $nick $chan]||[iso $nick $chan]} {
  set aika [lindex [split $text] end]
  if {[string is digit $aika]||$aika==""} {
   set sp(lukko) 1
   set sp(lukottaja) $nick
   set sp(lukkotimer) [timer $aika "sp:lukko -poista"]
   putmsg $chan ":: Sanapeli lukittu $aika\minuutiksi (lukon asettaja $nick) ::"
   putnotc $nick "Lähetän sinulle ilmoituksen kun sanapeli on taas aktiivinen"
   return 1
  } else {putnotc $nick "Anna aika minuuteissa"; return 0}
 }
}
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
 if {[sp:onjodb [lindex [split $text :] 0]]} {putmsg $nick "sana on jo lisätty, keksi uusi"; return 0}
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
 if {![info exists sp(sanalista)]} {sp:refdb}
 if {[lsearch $sp(sanalista) $sana]>=0} {return 1} {return 0}
}
proc sp:refdb {} {
 global sp
 set sp(sanalista) {}
 set file [open $sp(tiedosto) r]
 set sp(raw) [read -nonewline $file]
 close $file
 foreach i [split $sp(raw) \n] {
  lappend sp(sanalista) [lindex [split $i :] 0]
 }
 return 1
}
proc sp:nohl {nicks chan} {
 set nohl {}
 foreach i $nicks {
  if {[onchan $i $chan]} {
   set len [string length $i]
   set randchr [rand $len]
   #if {!$randchr} {set randchr 1}
   set tmp [string replace $i $randchr $randchr *]
   lappend nohl $tmp
  } else {lappend nohl $i}
 }
 return $nohl 
}



putlog ":: Sanapeli v2.2 :: Ladattu ::"
