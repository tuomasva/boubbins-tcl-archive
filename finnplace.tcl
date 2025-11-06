##
# Finnplace dictionary rippper, irc announcer
# joo se siitä lontoosta, eli scripti hakee sanoi finnplacesta (http://www.tracetech.net:8081/)
# ja kertoo outputin kanavalle irkkiin (fin-eng-fin)
#
# boubbin #tcl @ QuakeNet
# Aloitettu: 03/03/08
# viime update: 09/03/08
# v. 1.1
##

# RTodo
# -piste haussa bug				OK 07/03/2008
# -!word ja siihen englantilainen l1on
# -fraasien/lyhyiden lauseiden kääntö 		OK 07/03/2008
# -sanojen lkm
# -automaattihaku "öisin"			OK 07/03/2008
#


##

# Aseta tähän komennot joilla sanoja haetaan
set finn(triggerit) {!sana .sana .käännä !käännä .kaanna !kaanna -sana -kaanna -käännä !word !translate .word .translate}

# Aseta tähän aika millisekunneissa kauanko vaustausta palvelimelta odotetaan
set finn(timeout) {5000}

# Haluatko tallentaa haetut sanat paikalliselle kiintolevylle ?
# 1 = kyllä
# 0 = ei
set finn(tallennus) "1"

# Aseta tähän tiedosto johon sanat tallennetaan
# (tiedosto luodaan automaagisesti ensimmäisella käynnistyskerralla)
set finn(tiedosto) {db/finn.db}

# Tässä on sivuston osoita, mikäli huomaat sen muuttuneen voit vaihtaa sen tähän
set finn(url) {http://www.tracetech.net:8081/?}

# Millä kanavailla sanakirja toimii?
# (jätä tyhjäksi jos kaikilla)
set finn(kanavat) {}

# Millä kanavilla et halua scriptin toimivan?
set finn(kanavatei) {#help.script #help #quakenet #swe}

# Käännökset sanalle ilmoitetaan .. ?
# 0 = kanavalle
# 1 = privaan
set finn(announcemode) "0"

# Kuka käyttää ?
# 1 = vain opit         (@ tai +o flagi kanavalla)
# 2 = opit ja voicet    (@/+ tai o/v flagi kanavalla kanavalla)
# 3 = ystävät           (+f flagi kanavalla (flagi on oltava myös opeilla ja voiceilla)
# 4 = kuka vain         (kaikki voivat käyttää)
# 5 = sanakirja ei käytöstä
set finn(usemode) "4"

# Palvelun ruuhkautumisen estämiseksi käytetään www-hakujen
# välissä viivettä, aseta se tähän sekunneissa
set finn(wwwdelay) "7"

# Tähän voit laittaa viiveen sekunneissa jota käytetään jokaisen haun välissä
set finn(delay) "10"

# Haluatko käyttää automaagista hakua ?
# Mikäli olet kiinnostunut tästä ominaisuudesta lue alla oleva spämmi:
#
## Automaaginen tarkoittaa lyhyesti sanottuna sitä että botti hakee itsestään
## dabasesta puuttuvia sanojen vastineita tietyin ehdoin. 
## Automaagisesti haettavat sanat ovat jo haettujen sanojen kääännöksiä!
##
## esimerkki:
## Databasessa on sana "six" jolla on käännökset: kuusi ja kuutonen
## Joku haluaa tietää sanan "kuusi" käännökset englanniksi ja hakee niitä botilta
## jolloin botti ottaa yhteyden palveluun ja hakee käännökset, VAIKKA sanan kuusi
## käännöksenä voisi toimia sana "six" joka on jo tiedossa on "kuusi" sanalla
## myös monia muita merkityksia kuten: fir, fir-tree, six, spruce
##
## Botti täydentää siis järjestyksessä jokaisen sanan merkityksen käännökset databaseen
## ja näin kerää huomattavan määrän lisäsanoja!
## Liian abusen välttämiseksi automaagisen haun asetukset ovat kiinteät ja niitä ei voi muuttaa!
## Botti noutaa 0-4 käännöstä tunnissa kun asetus on päällä sillä ehdolla että sanakirjaa ei ole
## käytetty ennen sanan hakua 10:een minuuttiin
#
# Käytetäänkö palvelua ?
# 1 = kyllä
# 0 = ei
set finn(automaaginenhaku) "0"


######
# Ei kande koskee näihi ellet tiedä tcl..
# tai jossei sulla oo hyvä tuuri

package require http
foreach i $::finn(triggerit) {bind pub - $i finn:pub}
bind time - * finn:automaaginenhaku:ydin
if {![file exists $::finn(tiedosto)]&&$finn(tallennus)} {
 set file [open $finn(tiedosto) w]
 puts $file "[unixtime]:[unixtime]:0"
 close $file
 putlog "Luotu finnplace database... (ensimmäinen käynnistyskerta)"
}
set finn(esto) "0"
set finn(lastwww) "[unixtime]"
##

proc finn:pub {nick host hand chan text} {
 global finn
 if {[lsearch [strlwr $finn(kanavatei)] [strlwr $chan]]>=0} {return 0}
 if {($finn(kanavat)!="")&&[lsearch [strlwr $finn(kanavat)] [strlwr $chan]]<0} {return 0}
 if {$finn(usemode)==1&&!([isop $nick $chan]||[matchattr $hand o|o $chan])} {
  return 0
 } elseif {$finn(usemode)==2&&!([isop $nick $chan]||[isvoice $nick $chan]||[matchattr $hand vo|vo $chan])} {
  return 0
 } elseif {$finn(usemode)==3&&![matchattr $hand f|f $chan]} {
  return 0
 } elseif {$finn(usemode)==5} {
  return 0
 }
 if {$finn(esto)} {putnotc $nick "Odota hetki ennen hakua.."; return 0}
 if {$text==""} {
  set tmp [finn:get:sanat]
  set wrd [lindex $tmp 1]
  set mrk [lindex $tmp 0]
  set avr [expr $mrk/$wrd.0]
  set average "[lindex [split $avr .] 0].[string range [lindex [split $avr .] 1] 0 1]" 
  putmsg $chan "Tietokannassa tällä hetkellä $wrd sanalle $mrk vastinetta (keskimäärin $average vastinetta/sana)"
  return 0
 }
 if {![string is alpha [string map {" " "" - ""} $text]]} {putnotc $nick "Vain kirjaimia"; return 0}
 set t [string tolower $text]
 set t [encoding convertto $t]
 set line [finn:get:sana $t]
 if {$finn(delay)} {set finn(esto) 1; utimer $finn(delay) "set finn(esto) 0"}
 if {$finn(announcemode)==2} {set $chan $nick}
 if {$line==5} {putmsg $chan "Sivusto on saavuttamattomissa"; return 0}
 if {$line==4} {putmsg $chan "Palvelu on ruuhkainen"; return 0}
 if {$line==3} {putmsg $chan "Yhteyden aikakatkaisu ($finn(timeout)ms)"; return 0}
 if {$line==2} {putmsg $chan "Käännöksiä ei löytynyt ($t) .."; return 0}
 if {$finn(announcemode)} {set target $nick} {set target $chan} 
 set sanat [lrange [split $line :] 0 end-1]
 set cached [lindex [split $line :] end]
 set kpl [llength $sanat]
 foreach i $sanat {
  set ct [lindex [split $i |] 1]
  if {[info exists types($ct)]} {append types($ct) ", [lindex [split $i |] 0]"} {set types($ct) "[lindex [split $i |] 0]"}
 }
 if {$cached} {putmsg $target "Käännökset sanalle ($t) : $kpl kpl (cached)"} {putmsg $target "Käännökset sanalle ($t) : $kpl kpl"}
 set top {}
 foreach i [array names types] { if {$top==""} {set top [list "$i [llength $types($i)]"]} {lappend top "$i [llength $types($i)]";} }
 set top [lsort -real -decreasing -index 1 $top]
 foreach i $top {
  set i [lindex [split $i] 0]
  putmsg $target "$i : $types($i)"
 }
}
proc finn:get:sana {sana} {
 global finn
 set line 0
 if {![info exists finn(db)]} {finn:lataa:db}
 if {$finn(db)==0} {finn:lataa:db}
 set sana [string map {" " +} $sana]
 if {[info exists finn(db-$sana)]} {
  if {![file exists $finn(tiedosto)]} {finn:tallenna:db}
  return "$finn(db-$sana):1"
 }
 set line [finn:get:wwwsana $sana]
 if {$line=="-1"} {return 1}
 if {$line=="-2"} {return 2}
 if {$line=="-3"} {return 3}
 if {$line=="-4"} {return 4}
 if {$line=="-5"} {return 5}
 return $finn(db-$sana):0
}
proc finn:lataa:db {} {
 global finn
 array unset finn db*
 set file [open $finn(tiedosto) r]
 set raw [read -nonewline $file]
 close $file
 foreach i [split $raw \n] {
  set word [string map {" " +} [lindex [split $i _] 0]]
  set merk [lindex [split $i _] 1]
  set finn(db-$word) "$merk"
  continue
 }
 set finn(db) [unixtime]
 return 1
}
proc finn:tee:tagit {ascii} {
 global finn
 set c {}
 set ascii $ascii
 foreach i [split $ascii {}] {
  append c [format %c [expr {[scan $i %c] -1}]]
 }
 return $c
}
proc finn:get:wwwsana {sana} {
 global finn
 set url $finn(url)
 # set query [http::formatQuery word $sana]
 set query [string map {" " %20 ä %E4 ö %F6} $sana]
 append url "word=$query"
 # set url "http://80.248.247.190/~boubbin/ka.html"
 set token [http::config -useragent Mozilla]
 catch {set token [http::geturl $url -timeout $finn(timeout)]} status
 if {$status=="connect failed "} {return -5}
 set finn(esto) 1
 utimer $finn(wwwdelay) "set finn(esto) 0"
 upvar #0 $token state
 if {$state(status)=="timeout"} {
  putlog "finnplace.tcl -- socket timeout $finn(timeout)millisekunttia"
  return -3
 }
 foreach i [split $state(body) \n] {
  if {[string match "*Server busy*" $i]} {return "-4"}
  if {[string match "*No words found*" $i]} {return "-2"}
  if {$i==""} {continue}
  set 1 [join [lindex [split $i] 0]]
  set 2 [join [lindex [split $i] 1]]
  if {$1=="var"&&[string length $2]==8} {
   set 4 [lindex [split $i] 3]
   break
  }
  continue
 }
 set finn(db-$sana) {}
 set 4 [string map {; ""} $4]
 set 4 [lindex [split $4 \"] 1]
 set tagillinen [finn:tee:tagit $4]
 regsub -all -- {<tr><td>|</td></tr>} $tagillinen "\n" rivitetty
 regsub -all -- {\<(.*?)>} $rivitetty "" tagiton
 set vastineet {}
 foreach i [split $tagiton \n] {
  if {($i==""||$i==" ")||[string match -nocase "." "$i"]} {continue}
  set i [string trimright $i " "]
  set i [string map {"  " " "} $i]
  if {[string match "*(*)" $i]} {set kana [lrange [split $i] 0 end-1]} {set kana $i}
  regsub -all -- {&auml;} $kana "ä" kana
  regsub -all -- {&ouml;} $kana "ö" kana
  putlog $kana
  if {[string match "*(*)" $i]} {set type "[lindex [split $i] end]"} {set type "(othr)"}
  if {$vastineet==""} {set vastineet "[join $kana]|$type"} {append vastineet ":[join $kana]|$type"}
 }
 set sana [string map {" " +} $sana]
 set finn(db-$sana) "$vastineet"
 if {$finn(tallennus)} {
  if {[finn:tallenna $sana $finn(db-$sana)]!=1} {
   putlog "Finnplace : Sanoja ei pystytty tallentamaan, osa saattanyt myös hävitä!"
   putlog "Tallennan db-välimuistin kokonaan tiedostoon.."
   finn:tallenna:db
   return -1
  }  
 } else {return 0}
}
proc finn:tallenna:db {} {
 global finn
 if {!$finn(tallennus)} {return 0}
 set unix [unixtime]
 set lkm [llength [array names finn db-*]]
 set ekaline "$unix:$unix:$lkm"
 set sanat {}
 foreach i [array names finn db-*] {
  lappend sanat "[string range [split $i] 3 end]_$finn($i)"
 }
 set sanat [join $sanat \n]
 set file [open $finn(tiedosto) w]
 puts $file "$ekaline"
 puts $file "$sanat"
 close $file
 putlog "Tallenttennu db :n sisältö $finn(tiedosto) tiedostoon.."
}

proc finn:tallenna {sana merkitykset} {
 global finn
 if {!$finn(tallennus)} {return 0}
 set file [open $finn(tiedosto) r]
 set raw [read -nonewline $file]
 close $file
 set ekaline [lindex [split $raw \n] 0]
 set muut [lrange [split $raw \n] 1 end]
 set ekalin3 "[lindex [split $ekaline :] 0]:[unixtime]:[expr {[lindex [split $ekaline :] 2]+1}]" 
 set sana [string map {+ " "} $sana]
 set file [open $finn(tiedosto) w]
 puts $file $ekalin3
 if {$muut!=""} {puts $file "[join $muut \n]"}
 puts $file "$sana\_$merkitykset"
 close $file
 return 1 
}
proc finn:automaaginenhaku:ydin {min hour day m y} {
 global finn
 if {!$finn(automaaginenhaku)} {return 0}
 if {!($min==00||$min==15||$min==30||$min==45)} {return 0}
 putlog "Finnplace \002automaaginen haku\002: kellonaika nastas.."
 if {![rand 3]} {return 0}
 putlog "Finnplace \002automaaginen haku\002: randomiki natsa!"
 global finn
 if {[expr {[unixtime]-$finn(lastwww)}]<600} {return 0}
 putlog "Finnplace \002automaaginen haku\002: 10min sanakirjan käyttöesto natsas!!"
 set random [expr {[rand 440]+1}]
 utimer $random finn:get:automaaginensana
 return 0
}
proc finn:get:automaaginensana {} {
 global finn
 putlog "Finnplace \002automaaginen haku\002: haetaan sana..."
 set haettava [finn:get:automaagisestihaetteava]
 if {$haettava==""} {putlog "Finnplace : automaaginensana oli tyhjä!"; return 0}
 putlog "Finnplace \002automaaginen haku\002: sana on: $haettava"
 if {[info exists finn(db-$haettava)]} {putlog "Finnplace : \002automaaginen sana oli jo databasessa\002!"; return 0}
 set result [finn:get:wwwsana $haettava]
 putlog "Finnplace \002automaaginen haku\002: haettu, result -> '$result'"
 return 0
}
proc finn:get:automaagisestihaetteava {} {
 global finn finnamg
 if {![info exists finnamg(db)]||$finnamg(kerrat)>=100} {
  putlog "Finnplace : automaaginen haku: firstrun tai \$finnamg(kerrat) = 100"
  set file [open $finn(tiedosto) r]
  set raw [read -nonewline $file]
  close $file
  set finnamsg(sanat) {}
  set onjo {}
  foreach i [lrange [split $raw \n] 1 end] {
   regsub -all -- {\((.*?)\)} [lindex [split $i _] 1] "" g
   set sanat [split [string map {| ""} $g] :]
   lappend onjo "[lindex [split $i _] 0]"
   if {[info exists ksanat]} {append ksanat " $sanat"} {set ksanat $sanat}
  }
  set g 0
  set x 0
  foreach i $ksanat {
   if {[string match *jump* $i]} {putlog $i}
   if {[lsearch -exact $onjo $i]>=0} {incr g; continue} {lappend finnamg(sanat) $i; incr x}
  }
  putlog "$g sanaa olijo lollotettu joten cvontinue... $x sanaa oli uusii"
  set finnamg(db) 1
  set finnamg(kerrat) 0
  set finnamg(index) 0
 }
 if {[info exists finnamg(index)]} {incr finnamg(index)} {set finnamg(index) 0}
 incr finnamg(kerrat)
 putlog "ANNETAAN SANA: [lindex $finnamg(sanat) $finnamg(index)]"
 putlog "FINNAMSGSANAT: $finnamg(sanat)"
 set c [lindex $finnamg(sanat) $finnamg(index)]
 return $c
}

proc finn:get:sanat {} {
	global finn
	set k 0
	set x 0
	set y [llength [array names finn db-*]]
	foreach i [array names finn db-*] {
		incr x [llength [split $finn($i) :]]
	}
	return "$x $y"
}


putlog "Sanakirja v1.0 ladattu : boubbin #tcl @ QuakeNet"
