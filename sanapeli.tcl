#########################################################
#
# Sanapeli v1.0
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
#         		com.gmail [at] boubbin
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
# To do:
#	  ((
#
#
#			CORE:
#					- -ajat N N N, vihjeenaika, kierrosaika, kierrostenväli-aika
#					- -vjak valitsin, anna ensin vihje, sitten kirjaimet
#					- -kjav valitsin, anna ensin kirjaimet sitten vihje
#					- -kirjaimet valitsin, anna kirjaimia vihjeiden sijasta
#					- -eivihje valitsin, ei vihjeitä
#					- -fast valitsin (=nopea peli), nopeat vihjeet
#
#			MISC:
#					- CONF!!!
#					- Käyttöohjeet komennoille
#					- Ensimmäistä kertaa pelaavan henkilön greettaus
#			STATSIT:
#				sp:spstats:
#					- korjauskerrat
#					- lopetuskerrat
#					- kuinka usein sekoitettu sana olisi ollut itsensä
#					- kuinka usein jo käytetty sana olisi tullut					
#
#				sp:stats
#					- pelin aloitus kerrat
#					- pelin lopetus kerrat
#					- sanojen lisäys kerrat
#
#
#
#
#
#
#
#	  ((
#				
###
#
# Conf ##########

# Komento jolla peli alkaa
set sp(komento-aloitus) "!sanapeli"

# Komento jolla peli lopetetaan kesken pelin
set sp(komento-lopeta) "!lopeta"

# Komento jolla voidaan privassa lisätä uusia sanoja peliin
set sp(komento-lisaa) "!lisää"

# Komento joka privaan lähetettäessä kertoo ohjeet sanojen lisäämisestä
set sp(komento-lisaa-ohjeet) "sanapeli"

# Komento jolla rikkinäinen sanapeli korjataan
set sp(komento-korjaa) "!korjaa"

# Komento joka kertoo sanapelin peliohjeet
set sp(komento-ohjeet) "!sanahelp"

# Komento joka kertoo sijoitukset
set sp(komento-stats-sijoitus) "!sijoitus"

# Komento joka kertoo top10 otteet tilastoista
set sp(komento-stats-top10) "!top10"

# Komento joka kertoo henkilökohtaiset tilastot
set sp(komento-stats-stats) "!stats"

# Komento joka tulostaa kanavalle databasea koskevat tilastot
set sp(komento-stats-db) "!db"

# Komento joka lisää sanan reportointi listalle (huono sana)
set sp(komento-report) "!report"

# Komento joka poistaa sanan reporet listalta
set sp(komento-unreport) "!unreport"

# Komento jolla uudet käyttäjät voivat rekisteröityä sanapeliin
# (HUOM henkilöt lisätään botin userlistaan)
set sp(komento-uudet) "!reg"

# Komento jolla botti kertoo urlin viime pelin statseihin
set sp(komento-lastgame) !lastgame

# Komento jolla tippi (ohje, ei liity itse peliin juuri mitenkään) annetaan kanavalle
set sp(komento-tip) !tip

# Komento jolla botti pÃ¤ivittÃ¤Ã¤ ohjeet kanavan topicciin
set sp(komento-topic) !topic

# Kanava jossa peliä pelataan (vain yksi kanava)
set sp(kanava) {#sanapeli}

# Tarvittavat oikeudet sanapelin pelaamiseen
set sp(triggeriliput) "-"

# Kierrosten maksimi määrä
set sp(maksimikierrokset) "80"

# Kierrosten minimi määrä
set sp(minimikierrokset) "2"

# Annetaanko pelissä vihjeitä kun sanaa on arvuuteltu x sekunttia?
# 1 = kyllä
# 0 = ei
set sp(annavihje) 1

# Mikäli ylempi asetus on yksi, aseta tähän aika (sekunneissa) jonka kuluttua vihje annetaan
set sp(vihjeenaika) "15"

# Aseta tähän aika (sekunneissa) kuinka kauan yhtä kierrosta pelaatan
set sp(kierroksenaika) "40"

# Aseta tähän aika (sekunneissa) kuinka nopeasti peli aloitetaan "!aloitus" komennon jälkeen
set sp(aloitapeli) "10"

# Käytetäänkö nettitilastoja kierroksista ? (Suositeltavaa)
# Sisältää hienon hienoa tietoa mm siitä kuinka lähellä arvaukset toisiaan olivat
# 1 = Käytössä
# 0 = Ei käytössä
set sp(annalastgame) 1

# Mikäli käytät lastgame-asetusta, aseta tähän url jossa tiedosto sijaitsee
# (HUOM!) Myöhemmin tässä conffissa annat tiedoston sijainnin /path/to/file tyylisesti
set sp(url-lastgame) "http://noubbin.hopto.org/~botit/sanapeli/overcheck/lastgame.html"

# KAIKKIIN ALLAOLEVIIN VIESTEJÄ KOSKEVIIN ASETUKSIIN
# VOI LISÄTÄ PAKSUNNUKSEN SEURAAVALLA TAGILLA:
# \002teskti joka tulee olla paksunnettua\002
# Esimerkiksi: "\002<nick>\002" tulostaisi nimimerkin paksunnettuna (bold)

# Viesti joka lähetetään kanavalle kun sanapeli käynnistetään
# Kaikkia <tageja> ei ole pakko laittaa viestiin
#
# <aika>        =       aika jonka jälkeen peli alkaa
# <nick>        =       henkilön nick joka aloitti pelin
# <kierrokset>  =       pelattavien kierrosten määrä
# <kesto>	= 	arvioitu pelinkesto minuuteissa
set sp(rivi-aloitus) {: Sanapeli alkaa <aika>sekunnin kuluttuja, aloittaja <nick> : Kierroksia <kierrokset>, arvioitu kesto <kesto>}

# Viesti joka lähetetään kanavalle kun sanan sekoitettu muoto annetaan
# Kaikkia <tageja> ei ole pakko laittaa viestiin
#
# <sekoitettu>  =       sana sekoitetussa muodossa
# <kierros>	=       pelattavan kierroksen numero
# <kierrokset>  =       pelattavien kierrokset lukumäärä
# Alla oleva oletusarvo näyttää esimerkiksi tältä:
# (@m0uho) [?] (1/15) Selvitä -> kmuuliok
set sp(rivi-sana) {\[?] (<kierros>/<kierrokset>) Selvitä -> \002<sekoitettu>\002}

# Viesti joka lähetetään kanavalle kun sana arvataan
# Kaikkia <tageja> ei ole pakko laittaa viestiin
#
# <sana>	=	arvattu sana
# <nick>	=	henkilön nick joka arvasi sanan
# <oikein>	=	satunnainen "oikein/good job" lausahdus
# <aika>	= 	aika joka kului sanan arvaamiseen
# <kehu>	=	satunnainen "hyvin tehty" lausahdus
# <arvaukset>	=	arvausten määrä kierroksella
#
# Alla oleva oletusarvo näyttää esimerkiksi tältä: 
# (@m0uho) [!] (lumiukko) boubbin on fire : Aikaa kului (20.49)! Seuraava on sun : (2)
set sp(rivi-oikein) {\[!] (<sana>) <nick> <oikein> : Aikaa kului (<aika>)! <kehu> : (Arvauksia: <arvaukset>)}

# Viesti joka lähetetään kanavalle kun sanaa ei keretä arvaamaan ja aika loppuu
# Kaikkia <tageja> ei ole pakko laittaa viestiin
# Esim <sana> tagin poisjättämien saattaa lisätä pelin elinkaarta kun sanat eivät paljastu niin helposti
#
# <sana>        =       arvattu sana
# <diss>        =       satunnainen "olette huonoja lausahdus
# <arvaukset>   =       arvausten määrä kierroksella
# Alla oleva oletusarvo näyttää esimerkiksi tältä:
# (@m0uho) [!] Kukaan ei arvannut, Mä arvasin ton heti! oikea sana oli (enigma)
set sp(rivi-aika) {\[!] (<sana>) Kukaan ei arvannut. <diss> : (<arvaukset>)}

# Viesti joka lähetetään kanavalle kun on aika antaa vihje
# Kaikkia <tageja> ei ole pakko laittaa viestiin
#
# <vihje>       =	sanasta annettava vihje
# <arvaukset>	=	arvausten määrä kierroksella
set sp(rivi-vihje) {\[!] Vihje: <vihje>}

#
set sp(lukituksenvaihto) 1

# filut ###############

# Tiedosto johon operaattorit voivat reportoida huonoja sanoja
set sp(file-report) "db/slista.bugs.txt"

# Tiedosto josta haetaan sanat, sekä tallennetaan uudet
set sp(tiedosto) "db/slista.txt"

# Tiedosto jossa on kaikkia pisteitä ja tilastoja koskevat tiedot
set sp(tiedot) "db/tiedot.txt"

# TipOfTheDay tiedoston sijainti ja nimi
set sp(tiedosto-tip) "db/sanapeli-tip.txt"

# Kansio johon talletetaan viime peliä koskevat tiedot
set sp(oc) "/home/botit/public_html/sanapeli/overcheck/"



# dont touch ##########

set sp(_hexjump) 10
set sp(_hexbegu) 90

# end #################

#
#
#
#
###########################################################


if {![info exists sp(on)]} {set sp(on) 0}
bind pub $::sp(triggeriliput) $sp(komento-aloitus) sp:aloitus
bind pub $::sp(triggeriliput) $sp(komento-lopeta) sp:lopeta
bind pub $::sp(triggeriliput) $sp(komento-korjaa) sp:korjaa
bind pub $::sp(triggeriliput) $sp(komento-ohjeet) sp:help
bind pub $::sp(triggeriliput) $sp(komento-report) sp:report
bind pub $::sp(triggeriliput) $sp(komento-unreport) sp:unreport
bind pub $::sp(triggeriliput) $sp(komento-lastgame) sp:lastgame
bind pub $::sp(triggeriliput) $sp(komento-stats-stats) sp:stats
bind pub $::sp(triggeriliput) $sp(komento-stats-top10) sp:top10
bind pub $::sp(triggeriliput) $sp(komento-stats-sijoitus) sp:sijoitus
bind pub $::sp(triggeriliput) $sp(komento-uudet) sp:reg
bind msg $::sp(triggeriliput) $sp(komento-lisaa) sp:lisaa
bind msg $::sp(triggeriliput) $sp(komento-lisaa-ohjeet) sp:helpp
bind pub $::sp(triggeriliput) $sp(komento-stats-db) sp:statsdb
bind pub $::sp(triggeriliput) $sp(komento-tip) sp:tippub
bind pub $::sp(triggeriliput) $sp(komento-topic) sp:topicset
bind join - "$::sp(kanava) *" sp:join
bind time - "05*" sp:tipoftheday

# sp:aloitus1
proc sp:aloitus {nick host hand chan text} {
 global sp rivit pisteet nopein
 if {[strlwr $chan]!=$::sp(kanava)} {qputmsg $chan "$nick sanapeliä voi pelata kanavalla $sp(kanava)"; return 0}
 if {$sp(on)} {putnotc $nick "Sanapeli on jo käynnissä (jos näin ei ole => !korjaa)"; return 0}
 if {[lindex [split $text] 0]=="-sanat"} {sp:refdb; qputmsg $chan "Lisättyjen sanojen lukumäärä on: ([llength $sp(sanalista)])"; return 0}
 if {[lindex [split $text] 0]=="-stats"} {sp:spstats; return 0}
 if {[info exists sp(lukko)]} {
  if {[lindex [split $text] 0]=="-lock"} {
   if {![isop $nick $chan]&&![iso $nick $chan]} {return 0}
   if {$sp(lukituksenvaihto)} {sp:lukko "$nick" "$chan" "$text"; return 0} {putnotc $nick "Lukitusta ei voi vaihtaa, odota että se loppuu"; return 0}
  }
  putnotc $nick "Sanapeli on lukittu. Odota että lukitus poistuu, lisää sillä aikaa sanoja peliin -> \002/msg $::botnick sanapeli"; return 0
 }
 if {[string match -nocase "*-lock *" $text]||[string match -nocase "*-lukko *" $text]} {sp:lukko "$nick" "$chan" "$text"; return 0}
 if {[info exists sp(lastgame)]} { if {[expr [unixtime]-$sp(lastgame)]<60} {putmsg $chan "Odota vielä ([expr 60-([unixtime]-$sp(lastgame))])s, ennekuin aloitat uuden pelin"; return 0} }
 if {![botisop $chan]} {putmsg $chan "Minun täytyy olla opattuna, jotta voimme pelata sanapeliä"; return 0}
 if {[llength $text]!=1} {putnotc $nick "Anna kierrosten lukumäärä 2-25, esim !sanapeli 7"; return 0}
 if {!($text<=$sp(maksimikierrokset)&&$text>=$sp(minimikierrokset))} {putnotc $nick "Anna kierrosten lukumäärä $sp(minimikierrokset)-$sp(maksimikierrokset)"; return 0}
 if {[info exists sp(odotetaanpelaajaa)]} {qputmsg $chan "Joku on jo aloittanut pelin, liity siihen komennolla !aloita $sp(kierrokset)"; return 0}
 set sp(kierrokset) [lindex $text 0]
 putmsg $chan ": ($nick) Haluaa pelata sanapeliä. Kuka tahansa voi aloittaa pelin (5min) aikana komennolla: !aloita $sp(kierrokset) :"
 set sp(aloittaja) $nick
 set sp(odotetaanpelaajaa) [lindex [split $host @] end]
 bind pub - !aloita sp:_aloita
 set sp(eipelaajaatimer) [utimer 300 sp:eipelaajaa]
 return 1
}
proc sp:_aloita {nick host hand chan text} {
 global sp
 if {[strlwr $chan]!=$::sp(kanava)} {qputmsg $chan "$nick sanapeliä voi pelata kanavalla $sp(kanava)"; return 0}
 set host [lindex [split $host @] end]
 if {$host==$sp(odotetaanpelaajaa)} {
  return 0
 } else {
  if {$text!=$sp(kierrokset)} {qputmsg $chan "Kierrosten lukumäärä väärä"; return 0}
  catch {[killutimer $sp(eipelaajaatimer)]}
  catch {[unbind pub - !aloita sp:_aloita]}
  unset sp(odotetaanpelaajaa)
  sp:aloita $sp(aloittaja) $host $hand $chan $text
 }
}
proc sp:eipelaajaa {} {
 global sp
 if {[info exists sp(odotetaanpelaajaa)]} {putmsg $sp(kanava) "Kukaan ei ilmoittautunut. Peli ei käynnisty"}
 unset sp(odotetaanpelaajaa)
 catch {[unbind pub - !aloita sp:_aloita]}
 return 0
}
proc sp:aloita {nick host hand chan text} {
 global sp
 if {[sp:alustus $nick $text]!=1} {putmsg $chan "Sanapelin alustuksessa virhe.."; return 0}
 if {[info exists sp(odotetaanpelaajaa)]} {unset sp(odotetaanpelaajaa)}
 set rivi "[string map {<aika> $sp(aloitapeli) <nick> $nick <kierrokset> $text <kesto> $sp(kesto)} $sp(rivi-aloitus)]"
 putquick "PRIVMSG $chan :[subst $rivi]"
 if {[string match "*c*" [getchanmode $sp(kanava)]]} {pushmode $chan "-c"}
 set sp(kierrosajastin) [utimer 10 sp:kierros]
}

# sp:alustus1
proc sp:alustus {nick text} {
 global sp rivit pisteet nopein kierrostiedot
 if {[info exists kierrostiedot]} {array unset kierrostiedot}
 if {[info exists rivit]} {array unset rivit}
 if {[info exists pisteet]} {array unset pisteet}
 if {[info exists nopein]} {array unset nopein}
 if {[info exists sp(nopeinnick)]} {unset sp(nopeinnick)}
 if {[info exists sp(nopein)]} {unset sp(nopein)}
 if {![info exists sp(sanalista)]} {sp:refdb}
 set kierrostiedot(0) $text
 set sp(oikein) 0
 set sp(aika) 0
 set sp(get) 0
 set sp(info) 0
 set sp(rivit) 0
 set sp(sekoitus-timer) 0
 set sp(sekoitus) 0
 set sp(kierros) 0
 set sp(aloitusaika) "[unixtime]"
 set sp(arvaukset_jalkeen) ""
 set sp(arvaukset_ennen) ""

 set sp(kierrokset) "$text"
 set sp(aloittaja) "$nick"
 set sp(korjaajat) ""
 set sp(korjaajatnumero) 0
 set sp(kesto) "[expr (((30*$text)+($text*7))/60)/2]min"
 set sp(va) 0
 set sp(on) 1
 return 1
}
# sp:spstats1
proc sp:spstats {} {
 global sp
 if {$sp(on)} {return 0}
 #      (1)         (2)          (3)         (4)       (5)      (6)     (7)        (8)        (9)          (10)
 # [kierrokset]:[peliaika]:[aikaloppunut]:[vihjeet]:[pisteet]:[rivit]:[nopein]:[nopeinnick]:[pisin]:[pisin kierrokset]
 set statsit [sp:haespstats]
 foreach {1 2 3 4 5 6 7 8 9 10} [split $statsit :] {continue}
 set 2 [expr $2/3600.0]
 set 9 [expr $9/60]
 set q [expr $6-$5]
 set r1 ": Pelattu ($1) kierrosta, yhteiskesto ([sp:round $2 1]) tuntia : pisin peli ($9) minuuttia ($10) kierroksella"
 set r2 ": Arvauksia ($6) kpl, joista oikeita ($5) : Annettuja vihjeitä ($4) : Pisteettömiä kierroksia ($3)"
 set r3 ": Nopein kierros ($7) sec, omistaja ([sp:nohl $8 $sp(kanava)])"
 putmsg $sp(kanava) $r1
 putmsg $sp(kanava) $r2
 putmsg $sp(kanava) $r3
 return 1  
}
# sp:haespstats1
proc sp:haespstats {} {
 global sp
 if {![file exists $sp(tiedot)]} {return 0}
 set file [open $sp(tiedot) r]
 set statsit [gets $file]
 close $file
 return $statsit
}
# sp:top10
proc sp:top10 {nick host hand chan text} {
 global sp
 if {$sp(on)==1||[strlwr $sp(kanava)]!=[strlwr $chan]} {return 0}
 if {$hand==""||$hand=="*"} {putnotc $nick "Et ole rekisteröitynyt -> !reg"; return 0}
 set type [lindex [split $text] 0]
 if {$type=="runkkaus"} {putmsg $sp(kanava) ": Top10(runkkaus) : 1. m0uho(INFINITE) 2. m0uho(INFINITE-1) 3. m0uho(INFINITE-2)"; return 0}
 if {$type==""} {set type "pisteet"}
 set type [sp:onstatstype $type]
 if {$type=="-1"} {
  putnotc $nick "Tuntematon tyyppi, mahdoliset tyypit: pelikerrat pisteet voitot toisena arvaukset arvaukset1arvaukset2 nopein/aika ratio sanat"
  return 0
 }
 if {$type==11} {set sp(get) 1}
 set tulos [sp:teetop10 $type]
 if {$sp(get)} {set sp(get) 0}
 if {$tulos==0} {putnotc $nick "Ei tuloksia sanapelistä"; return 0}
 set top10look ""
 set r 0
 foreach i [lrange $tulos 0 9] {
  incr r
  if {$type==8} {
   lappend top10look "$r. [join [lindex [split $i] end]]([lindex [split $i] 0]s)"
  } elseif {$type==10} {
   lappend top10look "$r. [join [lindex [split $i] end]]([lindex [split $i] 0]%, [lindex [split $i] 1] peliä)"
  } elseif {$type==11} {
   lappend top10look "$r. [sp:nohl [join [lindex [split $i] end]] $sp(kanava)]([lindex [split $i] 0], [lindex [split $i] 1]%)"
  } else {
   lappend top10look "$r. [join [lindex [split $i] end]]([lindex [split $i] 0])"
  }
 }
 set type [sp:onstatstype -$type]
 putquick "PRIVMSG $chan :: Top10($type) : [join $top10look] :"
}
# sp:teetop101
proc sp:teetop10 {type} {
 global sp
 set index $type
 set k 0
 if {![info exists sp(get)]} {set sp(get) 0}
 if {[file exists $sp(tiedot)]} {
  set file [open $sp(tiedot) r]
  set raw [read -nonewline $file]
  close $file
  set topx ""
  foreach i [split $raw \n] {
   incr k 
   if {$k<=1} {continue}
   if {$sp(get)==1} {
    set nimi [join [lindex [split $i :] 0]]
   } else {set nimi [sp:nohl [lindex [split $i :] 0] $sp(kanava)]}
   if {$index==0||$index==10} {
    set pelit [lindex [split $i :] 1]
    set voitot [lindex [split $i :] 3]
    if {$pelit<=10} {continue} {set tietue "[expr round(($voitot.0/$pelit)*100.0)]"; lappend tietue $pelit}
   } elseif {$type==11} {
    if {![validuser $nimi]} {continue}
    set kpl [getuser $nimi xtra sanat]
    if {$kpl==""||$kpl<1} {continue} {set tietue $kpl; lappend tietue "[expr round(($kpl/[llength $sp(sanalista)].0)*100)]"}
   } else {set tietue [lindex [split $i :] $index]}
   lappend tietue [join $nimi]
   lappend topx "$tietue"
   continue
  }
  if {$type==8} {set param -increasing} {set param -decreasing}
  set topxsort [lsort $param -real -index 0 $topx]
 } else {return 0}
 return "$topxsort"
}
# sp:stats1
proc sp:stats {nick host hand chan text} {
 global sp
 #   (1)         (2)        (3)      (4)       (5)      (6)        (7)          (8)       (9)  	        (10)
 # [handle]:[pelikerrat]:[pisteet]:[voitot]:[toisena]:[rivit]:[rivivoitot]:[rivitoiset]:[nopein]:[nopein x kertaa]
 set text [encoding convertto $text]
 if {$sp(on)==1||[strlwr $sp(kanava)]!=[strlwr $chan]} {return 0}
 if {$hand==""||$hand=="*"} {putnotc $nick "Rekisteröidy sanapeliin ensin"; return 0}
 set handle [lindex [split $text] end]
 if {[validuser $handle]} {set hand $handle; set nick $hand}
 set stats [sp:haestats $hand]
 if {$stats==0} {putnotc $nick "Yhtään peliä ei ole pelattu"; return 0}
 set flag [lindex [split $text] 0]
 if {[lsearch "-full -f -kaikki -k -all -a -täysi -t -muut -m" $flag]!="-1"} {
  foreach {1 2 3 4 5 6 7 8 9} [split $stats :] {
   set pelikerrat $1
   set pisteet $2
   set voitot $3
   set toisena $4
   set rivit $5
   set rivivoitot $6 
   set rivitoiset $7
   set nopein $8
   set nopeinx $9
  }
  set ratio [expr round(($voitot.0/$pelikerrat.0)*100.0)]
  set rivi ":: $nick\($hand) : Pelivoitot ($voitot/$pelikerrat, $ratio\%) : Toisena ($toisena) : Pisteet ($pisteet) : Arvaukset ($rivit) : Eniten arvauksia ($rivivoitot) kertaa : Toisiksi eniten arvauksia ($rivitoiset) kertaa : Nopein ($nopein\s) : Pelissä nopein ($nopeinx) kertaa ::"
 } else {
  foreach {1 2 3 4 5 6 7 8 9} [split $stats :] {
   set pelikerrat $1
   set voitot $3
   set pisteet $2
   set rivit $5
   set nopein $8
  }
  set ratio [expr round(($voitot.0/$pelikerrat.0)*100.0)]
  set rivi ":: $nick\($hand) : Pelivoitot ($voitot/$pelikerrat, $ratio\%) : Pisteet ($pisteet) : Arvaukset ($rivit) : Nopein ($nopein\s) ::"
 }
 putquick "PRIVMSG $chan :$rivi"
 return 1
}
# sp:haestats1
proc sp:haestats {hand} {
 global sp
 if {[file exists $sp(tiedot)]} {
  set file [open $sp(tiedot) r]
  set raw [read -nonewline $file]
  close $file
  foreach i [lrange [split $raw \n] 1 end] {
   set nimi [lindex [split $i :] 0]
   if {[strlwr $nimi]==[strlwr $hand]} {
    return [join [lrange [split $i :] 1 end] :]
   }
  }
 } else {return 0}
}
# sp:onjoreport1
proc sp:onjoreport {sana} {
 global sp
 set sana [encoding convertto $sana]
 set raw ""
 set x 0
 set g 0
 if {$sana=="-l"||$sana=="-list"} {set x 1; set g ""}
 if {[file exists $sp(file-report)]} {
  set file [open $sp(file-report) r]
  set raw [read -nonewline $file]
  close $file
 } else {return 0}
 foreach i [split $raw \n] {
  set saatu [lindex [split $i :] 0]
  if {$x} {lappend g [lindex [split $i :] 0]; set i "0"; continue}
  if {[strlwr $sana]==[strlwr $saatu]} {
   return "$i"
  } else {continue}
 }
 return $g
}
# sp:poistasana1
proc sp:poistasana {sana} {
 global sp
 set sana [encoding convertto $sana]
 set file1 [open $sp(tiedosto) r]
 set file2 [open $sp(tiedosto).backup w]
 set file3 [open $sp(tiedosto).BACKUP.[date] w]
 set raw [read -nonewline $file1]
 puts $file3 $raw
 close $file3
 close $file1
 set a 0
 set s 0
 if {[string match "*\\**" $sana]} {
  foreach i [split $raw \n] {
   set sanadb [lindex [split $i :] 0]
   if {[sp:onjoreport $sanadb]==0} {puts $file2 [strlwr $i]; continue}
   if {[string match -nocase $sana $sanadb]} {putlog "REMOVING $sanadb"; incr a; continue} {puts $file2 [strlwr $i]} 
  }
 } else {
  foreach i [split $raw \n] {set sanadb [lindex [split $i :] 0]; if {[strlwr $sana]==[strlwr $sanadb]} {incr a; continue} {puts $file2 [strlwr $i]} }
 }
 close $file2
 file delete $sp(tiedosto)
 file rename $sp(tiedosto).backup $sp(tiedosto)
 set file1 [open $sp(file-report) r]
 set file2 [open $sp(file-report).backup w]
 set raw [read -nonewline $file1]
 close $file1
 if {[sp:onjoreport $sana]!=0} {
  foreach i [split $raw \n] {set sanadb [lindex [split $i :] 0];  if {[strlwr $sana]==[strlwr $sanadb]} {incr s; continue} {puts $file2 [strlwr $i]} }
 } elseif {[string match "*\\**" $sana]} {
  foreach i [split $raw \n] {
   set sanadb [lindex [split $i :] 0]
   if {[string match -nocase $sana $sanadb]} {incr s; continue} {puts $file2 [strlwr $i]}
  }
  set s 1
 } else {set s 1}
 close $file2
 file delete $sp(file-report)
 file rename $sp(file-report).backup $sp(file-report)
 if {$a&&$s} {return $a} {return 0}
}
# sp:unreport1
proc sp:unreport {nick host hand chan text} {
 global sp
 if {[strlwr $chan]!=[strlwr $sp(kanava)]} {return 0}
 set text [encoding convertto $text]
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
# sp:report1
proc sp:report {nick host hand chan text} {
 global sp
 if {[strlwr $chan]!=[strlwr $sp(kanava)]} {return 0}
 set text [encoding convertto $text]
 set 1 [lindex [split $text] 0]
 set 2 [lindex [split $text] 1]
 set 3 [lrange [split $text] 2 end]
 if {$1=="-force"||$1=="-f"} {
  set text [lrange [split $text] 1 end]
 } elseif {$1=="-list"||$1=="-l"} {
  set g [sp:onjoreport -l]
  if {$g!=0} {
   putquick "PRIVMSG $chan ::: Reportoidut sanat ([llength $g]) : [join $g ,] ::"
   return 0
  } else {putquick "PRIVMSG $chan :Ei reportoituja sanoja"; return 0}
 } elseif {[lsearch "-p -r -del -remove -rem -poista -delete" $1]!="-1"} {
  if {![isop $nick $chan]&&![iso $nick $chan]} {putnotc $nick "Ei oikeuksia sanojen poistoon"; return 0}
  if {![sp:refdb]} {putnotc $nick "Databasen latauksen yhteydessä tapahtui virhe..."; return 0}
  set sana [lindex [split $text] 1]
  if {[string match "*\\**" $sana]} {
   set g [sp:poistasana $sana]
   if {$g} {putnotc $nick "Poistettu ($g) sanaa"; return 0} {putnotc $nick "Yhtään sanaa ei poistettu"; return 0}
  }
  if {![sp:onjodb $sana]} {putnotc $nick "Tuota sanaa ($sana) ei ole lisätty"; return 0}
  if {[sp:poistasana $sana]} {putnotc $nick "Sana poistettu"} {putnotc $nick "Virhe poistatettaessa sanaa..."}
  return 0
 } elseif {$1=="-korjaa"||$1=="-k"} {
  if {$sp(on)} {return 0}
  if {![isop $nick $chan]&&![iso $nick $chan]} {putnotc $nick "Ei oikeuksia korjata sanoja"; return 0}
  if {$2==""} {putmsg $chan "Anna sana joka on report listalla"; return 0}
  if {[sp:onjoreport $2]==0} {putmsg $chan "Sana ei ole report listalla"; return 0}
  if {$3==""} {putmsg $chan "Anna vihje sanalle"; return 0}
  if {[sp:poistasana $2]==1} {
   set rivi "$2\::$3"
   set tmp [sp:lisaa "-INSIDE" $host $hand $rivi]
   if {$tmp==18} {
    putmsg $chan "Sanan vihje korjattiin"; return 1
   } else {putmsg $chan "Sana poistettiin, mutta sanan lisääminen uudella vihjeellä ei onnistunut ($tmp)"; return 0}
  } else {putmsg $chan "Sanan poistaminen ei onnistut, uutta vihjettä ei lisätty"; return 0}
  return 1
 } elseif {$1=="-vihje"||$1=="-v"} {
  if {$sp(on)} {return 0}
  if {![isop $nick $chan]&&![iso $nick $chan]} {putnotc $nick "Ei oikeuksia vihjeiden katseluun"; return 0}
  if {$2==""} {putmsg $chan "Anna sana joka on report listalla"; return 0}
  if {[sp:onjoreport $2]==0} {putmsg $chan "Sana ei ole report listalla"; return 0}
  set vihje [lindex [split [sp:haesana $2] :] end]
  putmsg $chan ": Sanan($2) vihje on: [join $vihje] :"
  return 0
 } elseif {$text==""} {putquick PRIVMSG $chan :Anna reportoitava sana"
  return 0
 } elseif {([isop $nick $chan]||[iso $nick $chan])&&($1!="-force")} {
  putnotc $nick "Olet op, voit poistaa sanan suoraan. Jos silti haluat lisätä sanan muiden arvioitavaksi ja ehkä poistettavaksi käytä -force valitsinta"
  return 0
 }
 set sana [lindex [split $text] 0]
 set onjo [sp:onjoreport $sana]
 if {![sp:onjodb $sana]} {putnotc $nick "Sanaa ei ole lisätty peliin"; return 0}
 if {[sp:onjoreport $sana]==0} {
  if {[file exists $sp(file-report)]} {
   set file [open $sp(file-report) a]
   puts $file "$sana:[unixtime]:$nick:$hand"
   close $file
   putnotc $nick "Sana tallessa (en anna sitä pelissä niin kauan kun se on lisättynä)"
   return 1
  } else {
   set file [open $sp(file-report) w]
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
# sp:lopeta1
proc sp:lopeta {nick host hand chan text} {
 global sp
 if {[strlwr $chan]!=[strlwr $sp(kanava)]} {return 0}
 if {[info exists sp(lukko)]} {return 0}
 if {[info exists sp(odotetaanpelaajaa)]} {qputmsg $chan ": Sanapeliin odotetaan pelaajia, et voi lopettaa peliä nyt :"; return 0}
 if {$sp(on)==1} {
  if {$sp(kierros)>1} {qputmsg $sp(kanava) ": Peliä ei voi keskeyttää enää tässä vaiheessa :"; return 0}
  if {$nick=="$sp(aloittaja)"||[isop $nick $chan]} {
   set sp(on) 0
   set sp(kierrokset) 0
   catch {unbind pubm - "$sp(kanava) *" sp:rivit}
   catch {unbind pubm - "$sp(kanava) $sp(sana)" sp:oikeavastaus}
   catch {killutimer $sp(kierrosajastin)}
   catch {killutimer $sp(vihjeajastin)}
   pushmode $sp(kanava) +c
   putquick "PRIVMSG $sp(kanava) ::: Peli nollattu aloittajan pyynnöstä ::"; return 0
  } else {putnotc $nick "Ainoastaan pelin aloittaja voi lopettaa pelin ($sp(aloittaja))";return 0}
 } else {putnotc $nick "sanapeli ei ole päällä ;)"; return 0}
}
# sp:kierros1
proc sp:kierros {} {
 global sp kierrostiedot
 if {[info exists sp(lukko)]} {return 0}
 if {!$sp(on)} {putlog "Sanapeli: Kierros käynnistyi sanapelin ollessa pois päältä."; return 0}
 if {[info exists sp(arvaukset_jalkeen)]} {lappend kierrostiedot($sp(kierros)) $sp(arvaukset_jalkeen); unset sp(arvaukset_jalkeen)} {lappend kierrostiedot($sp(kierros)) ""}
 if {[info exists sp(arvaukset_ennen)]} {lappend kierrostiedot($sp(kierros)) $sp(arvaukset_ennen); unset sp(arvaukset_ennen)} {lappend kierrostiedot($sp(kierros)) ""}
 if {[info exists sp(kierros)]} {incr sp(kierros)} else {set sp(kierros) 1}
 if {$sp(kierros)==$sp(kierrokset)} {putquick "PRIVMSG $sp(kanava) :Viimeinen kierros! [sp:haekannustus]"}
 set sanaraw [sp:haesana]
 set sp(sana) [lindex [split $sanaraw :] 0]
 set sp(vihje) [lrange [split $sanaraw :] 2 end]
 set sana $sp(sana); set info $sp(info);
 set sp(kierrosrivit) 0
 set sp(onarvattu) 0
 
 if {$sana==""||$info==""} {
  putmsg $sp(kanava) "sanapeli error : (111) : välitä tämä viesti ylläpitäjälle."
  set sp(on) 0; set sp(kierros) 0
  return 0
 } else {
  set sekoitettu [strlwr [sp:sekoita $sp(sana)]]
  set rivi "[string map {<sekoitettu> $sekoitettu <kierros> $sp(kierros) <kierrokset> $sp(kierrokset)} $sp(rivi-sana)]"
  putquick "PRIVMSG $sp(kanava) :[subst $rivi]"
  set sp(ctime) [clock clicks]
  bind pubm - "$sp(kanava) *" sp:pubm
  set sp(kierrosajastin) [utimer $sp(kierroksenaika) sp:kierrosaika]
  if {$sp(annavihje)==1} {set sp(vihjeajastin) [utimer $sp(vihjeenaika) sp:vihjeaika]} 
  set kierrostiedot($sp(kierros)) "$sana [clock clicks]"
  set sp(va) 0
 }
} 
proc sp:Sekoita {sana} {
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
# sp:sekoita1
proc sp:sekoita {sana} {
 global sp
 set i [string length $sana]
 if {$i==1} {return}
 set sekoitettu [sp:Sekoita $sana]
 if {[strlwr $sana]==[strlwr $sekoitettu]} {
  if {$sp(sekoitus)>=10} {
   if {[info exists sp(sekoitus-timer)]} {incr sp(sekoitus-timer) 3} {set sp(sekoitus-timer) 3}
    incr sp(sekoitus)
    utimer $sp(sekoitus-timer) "sp:sekoita [subst $sana]"
  } else {
   incr sp(sekoitus)
   sp:sekoita $sana
  }
 } elseif {[strlwr $sana]!=[strlwr $sekoitettu]} {
  set sp(sekoitus) 0
  set sp(sekoitus-timer) 0
  return $sekoitettu
 }
}
proc sp:unbind {} {
 global sp
 catch {unbind pubm - "$sp(kanava) *" sp:pubm}
 return 1
}
proc sp:pubm {nick host hand chan text} {
 global sp
 set text [strlwr [encoding convertto $text]]
 if {[strlwr $sp(sana)]==[strlwr $text]} {sp:oikeavastaus2 $nick $host $hand $chan $text} {sp:rivit $nick $host $hand $chan $text}
}
# sp:oikeavastaus1
# sp:oikea1
proc sp:oikeavastaus2 {nick host hand chan text} {
 global sp rivit pisteet nopein kierrostiedot
 set text [encoding convertto $text]
 if {[strlwr $text]!=[strlwr $sp(sana)]} {return 0}
 if {$sp(onarvattu)==1} {sp:rivit $nick $host $hand $chan $text; return 0}
 if {[nick2hand $nick]=="*"} {sp:reg "$nick" "$host" "$hand" "$chan" "$text"; return 0}
 set sp(onarvattu) 1
 catch "killutimer $sp(kierrosajastin)"
 catch "killutimer $sp(vihjeajastin)"
 utimer 2 sp:unbind
 set sp(korjaajat) ""
 set sp(korjaajatnumero) "0"
 set kulunut "[expr ([clock clicks]-($sp(ctime))) / 1000000.0]"
 if {[string match *.* $kulunut]} {set kulunut [lindex [split $kulunut .] 0].[string range [lindex [split $kulunut .] end] 0 2]} 
 if {![info exists sp(nopein)]} {
  set sp(nopein) $kulunut; set sp(nopeinnick) $hand
 } else {
  if {$sp(nopein)>$kulunut} {
   set sp(nopein) $kulunut
   set sp(nopeinnick) $hand
  }
 }
 if {![info exists nopein($hand)]} {
  set nopein($hand) $kulunut
 } else {
  if {$nopein($hand)>$kulunut} {set nopein($hand) $kulunut}
 }
 incr sp(kierrosrivit)
 set rivi "[string map -nocase {<sana> $sp(sana) <nick> $nick <oikein> [sp:haeoikea] <aika> $kulunut <kehu> [sp:haekehu] <arvaukset> $sp(kierrosrivit)} $sp(rivi-oikein)]"
 putquick "PRIVMSG $sp(kanava) :[subst $rivi]"
 incr sp(oikein)
 set sp(kierrosrivit) 0
 if {[info exists sp(rivit)]} {incr sp(rivit)} {set sp(rivit) 1}
 if {![info exists rivit($hand)]} {set rivit($hand) 1} else {incr rivit($hand)} 
 if {![info exists pisteet($hand)]} {set pisteet($hand) 1} else {incr pisteet($hand)}
 if {$sp(va)==0} {lappend kierrostiedot($sp(kierros)) "0" "$hand [clock clicks]"} {lappend kierrostiedot($sp(kierros)) "$hand [clock clicks]"}
 if {$sp(kierros)==$sp(kierrokset)} {
  utimer 5 sp:jatka
  return 0
 } else {set sp(kierrosajastin) [utimer 10 sp:kierros]}
 return 1
}
proc sp:jatka {} {
 global sp kierrostiedot
 if {[info exists sp(arvaukset_jalkeen)]} {lappend kierrostiedot($sp(kierros)) $sp(arvaukset_jalkeen); unset sp(arvaukset_jalkeen)} {lappend kierrostiedot($sp(kierros)) ""}
 if {[info exists sp(arvaukset_ennen)]} {lappend kierrostiedot($sp(kierros)) $sp(arvaukset_ennen); unset sp(arvaukset_ennen)} {lappend kierrostiedot($sp(kierros)) ""}
 utimer 5 sp:kerropisteet
 return 0
}
# sp:kierrosaika1
proc sp:kierrosaika {} {
 global sp kierrostiedot
 set sp(korjaajat) ""
 set sp(korjaajatnumero) "0"
 catch {unbind pubm - "$sp(kanava) *" sp:pubm}
 set rivi [string map -nocase {<sana> $sp(sana) <diss> [sp:haediss] <arvaukset> $sp(kierrosrivit)} $sp(rivi-aika)]
 putquick "PRIVMSG $sp(kanava) :[subst $rivi]"
 incr sp(aika)
 set sp(kierrosrivit) 0
 set kierrostiedot($sp(kierros)) "0"
 if {$sp(kierros)==$sp(kierrokset)} {sp:kerropisteet} {set sp(kierrosajastin) [utimer 6 sp:kierros]}
}
# sp:vihjeaika1
proc sp:vihjeaika {} {
 global sp kierrostiedot
 incr sp(info)
 if {$sp(va)==1} {return 0}
 set sp(va) 1
 set rivi [string map -nocase {<vihje> $sp(vihje) <arvaukset> $sp(kierrosrivit)} $sp(rivi-vihje)]
 putquick "PRIVMSG $sp(kanava) :[join [subst $rivi]]"
 lappend kierrostiedot($sp(kierros)) "[clock clicks]"
}
# sp:kerropisteet1
proc sp:kerropisteet {} {
 global sp rivit pisteet kierrostiedot
 set sp(peliaika) [expr [unixtime] - $sp(aloitusaika)]
 if {[info exists sp(arvaukset_jalkeen)]} {lappend kierrostiedot($sp(kierros)) $sp(arvaukset_jalkeen); unset sp(arvaukset_jalkeen)}
 if {[info exists sp(arvaukset_ennen)]} {lappend kierrostiedot($sp(kierros)) $sp(arvaukset_ennen); unset sp(arvaukset_ennen)}
 sp:unbind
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
  qputmsg $sp(kanava) "\[!] Pelistä ei saatu minkäänlaisia tuloksia"
  set sp(on) 0
  set sp(kierros) 0
  return 1
 } else {
  set voittaja2 [lindex [split [lindex $pisteettop10 0]] 1]
  set toinen2 [lindex [split [lindex $pisteettop10 1]] 1]
  set riviv [lindex [split [lindex $rivittop10 0]] 1]
  set rivitoi [lindex [split [lindex $rivittop10 1]] 1]
  set voittaja [join [lindex [split [lindex $pisteettop10 0]] 1]]([lindex [split [lindex $pisteettop10 0]] 0])
  set toinen [join [lindex [split [lindex $pisteettop10 1]] 1]]([lindex [split [lindex $pisteettop10 1]] 0])
  set r1viv  [join [lindex [split [lindex $rivittop10 0]] 1]]([lindex [split [lindex $rivittop10 0]] 0])
  set r1vit [join [lindex [split [lindex $rivittop10 1]] 1]]([lindex [split [lindex $rivittop10 1]] 0])
 }
 if {$voittaja=="()"} {set voittaja "(ei kukaan)"}
 if {$toinen=="()"} {set toinen "(ei kukaan)"}
 if {$r1viv=="()"} {set r1viv "(ei kukaan)"}
 if {$r1vit=="()"} {set r1vit "(ei kukaan)"}
 putmsg $sp(kanava) "\[!] Peli päättyi! $sp(kierrokset) kierrosta pelattiin, tuloksia:"
 putmsg $sp(kanava) "\[!] Voittaja \\o/ $voittaja \\o/, toisena $toinen. Eniten arvauksia $r1viv, toisena $r1vit. Nopein $sp(nopeinnick)($sp(nopein))"
 putmsg $sp(kanava) "\[!] Oikeat vastaukset $sp(oikein)kpl :: Arvauksia $sp(rivit)kpl :: Aika loppui $sp(aika) kertaa :: Vihjeet $sp(info)kpl."
 if {$sp(annalastgame)} {putmsg $sp(kanava) "\[!] $sp(url-lastgame)"}
 putmsg $sp(kanava) "\[?] Kehitä sanapeliä lisäämällä sanoja => /msg $::botnick sanapeli"
 pushmode $sp(kanava) "+c"
 lappend kierrostiedot(0) $sp(peliaika)
 if {[sp:statstallennus $voittaja2 $toinen2 $riviv $rivitoi $pisteettop10]!=1} {
  putlog "SANAPELI: sp:talletamuut error. Unknown, vitun pitkä komento ei palauttanu 1:"
  putlog "-"
  putlog "(1)kierrokset (2)kesto (3)aikaloppui (4)annetutvihjeet (5)oikeat (6)arvaukset (7)voittaja (8)toinen (9)rivivoittaja (10)rivitoinen"
  putlog "@"
  putlog "(1)$sp(kierrokset) (2)$sp(peliaika) (3)$sp(aika) (4)$sp(info) (5)$sp(oikein) (6)$rivittop10 (7)$voittaja (8)$toinen (9)$r1viv (10)$r1vit"
  putlog "-"
 }
 sp:statsOc
 set sp(on) 0
 set sp(kierros) 0
 set sp(lastgame) [unixtime]
 return 1
}
proc sp:statsOc {} {
 global sp kierrostiedot
 # [sana] [aloitusaika] [vihjeenaika] {[arvaaja] [arvausaika]} {[arvaukset jälkeen [[nick] [aika] [sana]]]} {[arvaukset ennen [[nick] [aika] [sana]]]}
 if {!$sp(annalastgame)} {return 0}
 if {![file exists $sp(oc)]} {file mkdir $sp(oc)}
 set raw(full) "<html>"
 lappend raw(full) {<font face="Verdana" size=1>}
 lappend raw(full) {<BODY BGCOLOR=#000000 TEXT=white LINK=#00D993 VLINK=#71C2FF ALINK=#2FFFBB>}
 set raw(full1) [join $raw(full) \n]
 set raw(full) ""
 foreach i [lsort -integer [array names kierrostiedot]] {
  set sp(hexatm) $sp(_hexbegu)
  set raw($i) ""
  lappend raw($i) "Kierros ($i/$sp(kierrokset)):<br>"
  lappend raw($i) {<table style="font-size:12px" width="300">}
  lappend raw($i) {<tr bgcolor=#8B0000><td>#:</td><td>Ero:</td><td>Nick:</td><td>Arvaus:</td></tr>}
  set _vihje 0
  if {$i==0} {
   continue
  } else {
   if {[llength $kierrostiedot($i)]==6} {
    set x 0
    set k $kierrostiedot($i)
    set sana [lindex $k 0]
    set alkuaika [lindex $k 1]
    set vihje [lindex $k 2]
    set oikea [lindex $k 3]
    set oikeaaika [lindex $oikea 1]
    set oikeanick [lindex $oikea 0]
    set ae [lindex $k 5]
    set aj [lindex $k 4]
    set hex [sp:haehex]
    set murtohetki_ms [lindex [split $oikeaaika .] 0].[string range [lindex [split $oikeaaika .] end] 0 4]
    if {$vihje==0} {set _vihje 1}
    foreach _i $ae {
     if {$_i==""} {break}
     set hex [sp:haehex]
     incr x
     set _ika [lindex $_i 1]
     set _ick [lindex $_i 0]
     set _ana [lindex $_i 2]
     set _ero [expr ($_ika-$oikeaaika.0)/1000000.0]
     if {$_ero>=$vihje&&!$_vihje} {lappend raw($i) "<tr bgcolor=#004DFF><td></td><td><b>Vihje</b></td><td></td><td></td></tr>"; set _vihje 1}
     set _ero [lindex [split $_ero .] 0].[string range [lindex [split $_ero .] end] 0 4]
     lappend raw($i) "<tr bgcolor=$hex><td>$x.</td><td>$_ero</td><td>$_ick</td><td>$_ana</td></tr>"
    }
    if {!$_vihje} {lappend raw($i) "<tr bgcolor=#004DFF><td></td><td><b>Vihje</b></td><td></td><td></td></tr>"; set _vihje 1}
    incr x
    lappend raw($i) "<tr bgcolor=$hex><td><font color=blue>$x.</td><td><font color=blue>+0.00000</td><td><font color=blue>$oikeanick</td><td><font color=blue>$sana</td></tr>"
    foreach _i $aj {
     if {$_i==""} {break}
     set hex [sp:haehex]
     incr x
     set _ika [lindex $_i 1]
     set _ick [lindex $_i 0]
     set _ana [lindex $_i 2]
     set _ero [expr ($_ika-$oikeaaika.0)/1000000.0]
     set _ero [lindex [split $_ero .] 0].[string range [lindex [split $_ero .] end] 0 4]
     lappend raw($i) "<tr bgcolor=$hex><td>$x.</td><td>+$_ero</td><td>$_ick</td><td>$_ana</td></tr>"
    }
   }
  }
  lappend raw($i) "<tr bgcolor=#8B0000><td></td><td></td><td></td><td></td></tr>"
  lappend raw($i) {</table><br><br>}
  lappend raw(full) [join $raw($i) \n]
 }
 set file [open "$sp(oc)/lastgame.html" w]
 puts $file $raw(full1)
 puts $file [join $raw(full) \n]
 puts $file {</body>}
 puts $file {</html>}
 close $file
}

# sp:statstallennus1
proc sp:statstallennus {voittaja toinen rivitvoittaja rivittoinen pisteettop10} {
 global sp pisteet rivit nopein nickit
 if {!$sp(on)} {
  putlog "SANAPELI: Stasien tallennus ilman että pelattiin (hack?), muuttujat:"
  putlog "[join "$voittaja2 $toinen2 $riviv $rivitoi $pisteettop10" \n]"
  putlog "voittaja toinen rivitvoittaja rivittoinen pisteettop10"
  return 0
 }
 array unset nickit
 if {[file exists $sp(tiedot)]} {
  set file [open $sp(tiedot) r]
  set raw [read -nonewline $file]
  close $file
  set x 0 
  set ekarivi ""
  foreach i [split $raw \n] {
   incr x
   if {$x==1} {
    set c 0
    set fast 0
    set long 0
    foreach z [split $i :] {
     switch -- $c {
      0 {lappend ekarivi [incr z $sp(kierrokset)]}
      1 {lappend ekarivi [incr z $sp(peliaika)]}
      2 {lappend ekarivi [incr z $sp(aika)]}
      3 {lappend ekarivi [incr z $sp(info)]}
      4 {lappend ekarivi [incr z $sp(oikein)]}
      5 {lappend ekarivi [incr z $sp(rivit)]}
      6 {if {$sp(nopein)<$z} {lappend ekarivi $sp(nopein); set fast 1} {lappend ekarivi $z} }
      7 {if {$fast} {lappend ekarivi $sp(nopeinnick)} {lappend ekarivi $z} }
      8 {if {$sp(peliaika)>$z} {lappend ekarivi $sp(peliaika); set long 1} {lappend ekarivi $z} }
      9 {if {$long} {lappend ekarivi $sp(kierrokset)} {lappend ekarivi $z} }
     }
     incr c
    }
   } elseif {$x>1} {
    set c -1
    set nimi [lindex [split $i :] 0]
    set nickit($nimi) ""
    foreach z [lrange [split $i :] 1 end] {
     incr c
     switch -- $c {
      0 {if {[info exists pisteet($nimi)]} {lappend nickit($nimi) [incr z]} {lappend nickit($nimi) $z} }
      1 {if {[info exists pisteet($nimi)]} {lappend nickit($nimi) [incr z $pisteet($nimi)]} {lappend nickit($nimi) $z} } 
      2 {if {[strlwr $nimi]=="[strlwr $voittaja]"} {lappend nickit($nimi) [incr z]} {lappend nickit($nimi) $z} } 
      3 {if {[strlwr $nimi]=="[strlwr $toinen]"} {lappend nickit($nimi) [incr z]} {lappend nickit($nimi) $z} } 
      4 {if {[info exists rivit($nimi)]} {lappend nickit($nimi) [incr z $rivit($nimi)]} {lappend nickit($nimi) $z} }
      5 {if {[strlwr $nimi]=="[strlwr $rivitvoittaja]"} {lappend nickit($nimi) [incr z]} {lappend nickit($nimi) $z} }
      6 {if {[strlwr $nimi]=="[strlwr $rivittoinen]"} {lappend nickit($nimi) [incr z]} {lappend nickit($nimi) $z} } 
      7 {if {[info exists nopein($nimi)]} {
          if {$nopein($nimi)<$z} {
           lappend nickit($nimi) $nopein($nimi)
          } else {lappend nickit($nimi) $z}
         } else {lappend nickit($nimi) $z} 
        }
      8 {if {[strlwr $sp(nopeinnick)]==[strlwr $nimi]} {lappend nickit($nimi) [incr z]} {lappend nickit($nimi) $z} }
     }
    }
   }
  }
  foreach i $pisteettop10 {
   set nimi [join [lindex [split $i] end]]
   if {[info exists nickit($nimi)]} {continue}
   set nickit($nimi) ""
   lappend nickit($nimi) 1
   lappend nickit($nimi) $pisteet($nimi)
   if {[strlwr $nimi]=="[strlwr $voittaja]"} {lappend nickit($nimi) 1} {lappend nickit($nimi) 0}
   if {[strlwr $nimi]=="[strlwr $toinen]"} {lappend nickit($nimi) 1} {lappend nickit($nimi) 0}
   lappend nickit($nimi) $rivit($nimi)
   if {[strlwr $nimi]=="[strlwr $rivitvoittaja]"} {lappend nickit($nimi) 1} {lappend nickit($nimi) 0}
   if {[strlwr $nimi]=="[strlwr $rivittoinen]"} {lappend nickit($nimi) 1} {lappend nickit($nimi) 0}
   lappend nickit($nimi) $nopein($nimi)
   if {[strlwr $sp(nopeinnick)]==[strlwr $nimi]} {lappend nickit($nimi) 1} {lappend nickit($nimi) 0}
  }
 } else {
  putlog "SANAPELI: tiedostoa pisteista ei löytynyt, loin uuden"
  set ekarivi ""
  lappend ekarivi $sp(kierrokset)
  lappend ekarivi $sp(peliaika)
  lappend ekarivi $sp(aika)
  lappend ekarivi $sp(info)
  lappend ekarivi $sp(oikein)
  lappend ekarivi $sp(rivit)
  lappend ekarivi $sp(nopein)
  lappend ekarivi $sp(nopeinnick)
  lappend ekarivi $sp(peliaika)
  lappend ekarivi $sp(kierrokset)
  foreach i $pisteettop10 {
   set nimi [lindex [split $i] end]
   set nickit($nimi) ""
   lappend nickit($nimi) 1
   lappend nickit($nimi) $pisteet($nimi)
   if {[strlwr $nimi]=="[strlwr $voittaja]"} {lappend nickit($nimi) 1} {lappend nickit($nimi) 0}
   if {[strlwr $nimi]=="[strlwr $toinen]"} {lappend nickit($nimi) 1} {lappend nickit($nimi) 0}
   lappend nickit($nimi) $rivit($nimi)
   if {[strlwr $nimi]=="[strlwr $rivitvoittaja]"} {lappend nickit($nimi) 1} {lappend nickit($nimi) 0}
   if {[strlwr $nimi]=="[strlwr $rivittoinen]"} {lappend nickit($nimi) 1} {lappend nickit($nimi) 0}
   lappend nickit($nimi) $nopein($nimi)
  }
 }
 set file [open $sp(tiedot).bu w]
 puts $file [join $ekarivi :]
 foreach i [array names nickit] {
  puts $file "$i:[join $nickit($i) :]"
 }
 close $file
 if {[file exists $sp(tiedot)]} {
  file copy $sp(tiedot) $sp(tiedot).BACKUP.[date].[rand 999999]
  file delete $sp(tiedot)
  file rename $sp(tiedot).bu $sp(tiedot)
 } else {
  file rename $sp(tiedot).bu $sp(tiedot)
 }
 return 1
}
# sp:rivit1
proc sp:rivit {nick host hand chan text} {
 global sp rivit kierrostiedot
 set text [strlwr [encoding convertto $text]]
 if {[strlwr $text]==[strlwr $sp(sana)]} {
  if {[info exists sp(arvaukset_jalkeen)]} {lappend sp(arvaukset_jalkeen) "$hand [clock clicks] $text"} {set sp(arvaukset_jalkeen) "[list "$hand [clock clicks] $text"]"}
  return 0
 }
 if {[sp:eiolearvaus $text]==1} {return 0}
 if {[llength $text]==1} {
  incr sp(kierrosrivit)
  if {[info exists rivit($hand)]} {incr rivit($hand)} {set rivit($hand) 1}
  if {[info exists sp(rivit)]} {incr sp(rivit)} {set sp(rivit) 1}
  if {$sp(onarvattu)==1} {
   if {[info exists sp(arvaukset_jalkeen)]} {lappend sp(arvaukset_jalkeen) "$hand [clock clicks] $text"} {set sp(arvaukset_jalkeen) "[list "$hand [clock clicks] $text"]"}
  } else {
   if {[info exists sp(arvaukset_ennen)]} {lappend sp(arvaukset_ennen) "$hand [clock clicks] $text"} {set sp(arvaukset_ennen) "[list "$hand [clock clicks] $text"]"}
  }
 } else {return 0}
}
proc sp:haesijoitus {hand type} {
 global sp
 set sp(get) 1
 set raw [sp:teetop10 $type]
 set sp(viimeinensija) [llength $raw]
 set hand [strlwr $hand]
 set nextbreak 0
 set sijoitus 0
 set sp(get) 0
 set last ""
 set next ""
 foreach i $raw {
  incr sijoitus
  set handle [join [strlwr [lindex [split $i] end]]]
  set tulos [lindex [split $i] 0]
  if {$nextbreak} {set next "[list $sijoitus $tulos $handle]"; break}
  putlog "$hand==$handle"
  if {$hand==$handle} {set nextbreak 1; set handle1 "$sijoitus $tulos $handle"; continue}
  set last "[list $sijoitus $tulos $handle]"
  continue
 }
 return "[list $handle1 $last $next]"
}
# sp:sijoitus1
proc sp:sijoitus {nick host hand chan text} {
 global sp
 set sp(viimeinensija) 0
 if {$sp(on)==1||[strlwr $sp(kanava)]!=[strlwr $chan]} {return 0}
 if {![file exists $sp(tiedot)]} {putnotc $nick "ei tallennettuja sijoituksia."; return 0}
 if {$hand==""||$hand=="*"} {putnotc $nick "Et ole rekisteröitynyt -> !reg"; return 0}
 set 1 [lindex [split $text] 0]
 set 2 [lindex [split $text] 1]
 if {$text==""} {
  set sijoitusraw [sp:haesijoitus $hand 2]
 } elseif {[validuser $1]||[nick2hand $1]!=""} {
  if {[validuser $1]} {set hand $1} {set hand [nick2hand $1]}
  if {$2==""} {
   set sijoitusraw [sp:haesijoitus $hand 2]
  } elseif {[sp:onstatstype $2]!=0} {
   set type [sp:onstatstype $2]
   set sijoitusraw [sp:haesijoitus $hand $type]
  } else {putnotc $nick "Stats tyyppiä ($2) ei löytynyt, oltava: "; return 0}
 } elseif {[sp:onstatstype $1]!=0} {
  set type [sp:onstatstype $1]
  set sijoitusraw [sp:haesijoitus $hand $type]
 } else {putnotc $nick "Handlella ($1) ei löytynyt tietoja"; return 0}

 if {[sp:onstatstype $2]>0} {set type $2} { if {[sp:onstatstype $1]>0} {set type $1} {set type pisteet} }
 set handle [lindex $sijoitusraw 0]
 set edessa [lindex $sijoitusraw 1]
 set takana [lindex $sijoitusraw 2]
 if {$edessa==""} {
  set sijoitus [lindex $handle 0]
  set pisteet [lindex $handle 1]
  set takanah [sp:nohl [lindex $takana end] $chan]
  set takanap [lindex $takana 1] 
  putquick "PRIVMSG $chan :: Sijoitus($type): [sp:nohl $hand $chan] : ($sijoitus/$sp(viimeinensija)), tuloksella ($pisteet) : Takana ($takanah\($takanap)) :"
  return 0  
 } elseif {$takana==""} {
  set sijoitus [lindex $handle 0]
  set pisteet [lindex $handle 1]
  set edessah [sp:nohl [lindex $edessa end] $chan]
  set edessap [lindex $edessa 1]
  qputmsg $chan ": Sijoitus($type): [sp:nohl $hand $chan] : ($sijoitus/$sp(viimeinensija)), tuloksella ($pisteet) : Edessä ($edessah\($edessap)) :"
  return 0
 } else {
  set sijoitus [lindex $handle 0]
  set pisteet [lindex $handle 1]
  set takanah [sp:nohl [lindex $takana end] $chan]
  set takanap [lindex $takana 1]
  set edessah [sp:nohl [lindex $edessa end] $chan]
  set edessap [lindex $edessa 1]
  qputmsg $chan ": Sijoitus($type): [sp:nohl $hand $chan] : ($sijoitus/$sp(viimeinensija)), tuloksella ($pisteet) :: Edessä ($edessah\($edessap)) : Takana ($takanah\($takanap)) :"
  return 0
 }
}
proc sp:onstatstype {type} {
 
 switch -- $type {
   pelikerrat  {return 1}
   pelit       {return 1}
   pisteet     {return 2}
   points      {return 2}
   voitot      {return 3}
   voitto      {return 3}
   toisena     {return 4}
   toinen      {return 4}
   arvaukset   {return 5}
   rivit       {return 5}
   rivit1      {return 6}
   arvaukset1  {return 6}
   arvaukset2  {return 7}
   rivit2      {return 7}
   aika        {return 8}
   nopeus      {return 8}
   nopein      {return 9}
   ratio       {return 10}
   voittoratio {return 10}
   sanat       {return 11}
   lisätyt     {return 11}
 }
 switch -- $type {
   -1          {return pelikerrat}
   -2          {return pisteet}
   -3          {return voitot}
   -4          {return toisena}
   -5          {return arvaukset}
   -6          {return rivit1}
   -6          {return arvaukset1}
   -7          {return arvaukset2}
   -8          {return aika}
   -9	       {return nopein}
   -10         {return ratio}
   -11         {return lisätytsanat}
   default     {return -1}   
 }
 return 0
}
# sp:haeoikea1
proc sp:haeoikea {} {
 global sp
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
 set nollaus [expr [llength $oikea]]
 set k [rand [llength $oikea]]
 set line "[lindex $oikea $k]"
 set t 0
 while {1} {
  incr t
  if {$t==100} {
   putlog "SANAPELI: sp:haeoikea, haku nestasi 100 kertaa, nollataan nollaaja ja haetaan uudestaa -- no prolem :)"
   putlog "\$sp(haeoikea): $sp(haeoikea)"
   putlog "\$sp(haeoikeanollaus) : $sp(haeoikeanollaus)"
   putlog "\$nollaus : $nollaus" 
   set sp(haeoikeanollaus) 1; unset sp(haeoikea); set t 0
   putlog "Ok, nollasin muuttujat, haku jatkuu (jos tämä viesti tulee monta kertaa peräkkäin, ota yhteys authoriin)"
   continue
  }
  set k [rand [llength $oikea]]
  set line "[lindex $oikea $k]"
  if {[info exists sp(haeoikea)]} {
   if {[lsearch $sp(haeoikea) $line]>=0} {continue} {lappend sp(haeoikea) $line; break}   
  } else {set sp(haeoikea) $line; break}
 }
 if {[info exists sp(haeoikeanollaus)]} {incr sp(haeoikeanollaus)} {set sp(haeoikeanollaus) 1}
 if {$sp(haeoikeanollaus)==$nollaus} {set sp(haeoikeanollaus) 1; unset sp(haeoikea)}
 return $line
}
# sp:haekehu1
proc sp:haekehu {} {
 global sp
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
  "Hapokasta!"
 }
 set nollaus [expr [llength $oikea]]
 set k [rand [llength $oikea]]
 set line "[lindex $oikea $k]"
 set t 0
 while {1} {
  incr t
  if {$t==100} {
   putlog "SANAPELI: sp:haeoikea, haku nestasi 100 kertaa, nollataan nollaaja ja haetaan uudestaa -- no prolem :)"
   putlog "\$sp(haekehu): $sp(haekehu)"
   putlog "\$sp(haekehunollaus) : $sp(haekehunollaus)"
   putlog "\$nollaus : $nollaus"
   set sp(haekehunollaus) 1; unset sp(haekehu); set t 0
   putlog "Ok, nollasin muuttujat, haku jatkuu (jos tämä viesti tulee monta kertaa peräkkäin, ota yhteys authoriin)"
   continue
  }
  set k [rand [llength $oikea]]
  set line "[lindex $oikea $k]"
  if {[info exists sp(haekehu)]} {
   if {[lsearch $sp(haekehu) $line]>=0} {continue} {lappend sp(haekehu) $line; break}
  } else {set sp(haekehu) $line; break}
 }
 if {[info exists sp(haekehunollaus)]} {incr sp(haekehunollaus)} {set sp(haekehunollaus) 1}
 if {$sp(haekehunollaus)==$nollaus} {set sp(haekehunollaus) 1; unset sp(haekehu)}
 return $line
}
# sp:haekannustus1
proc sp:haekannustus {} {
 global sp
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
 set nollaus [expr [llength $oikea]]
 set k [rand [llength $oikea]]
 set line "[lindex $oikea $k]"
 set t 0
 while {1} {
  incr t
  if {$t==100} {
   putlog "SANAPELI: sp:haeoikea, haku nestasi 100 kertaa, nollataan nollaaja ja haetaan uudestaa -- no prolem :)"
   putlog "\$sp(haekan): $sp(haekan)"
   putlog "\$sp(haekannollaus) : $sp(haekannollaus)"
   putlog "\$nollaus : $nollaus"
   set sp(haekannollaus) 1; unset sp(haekan); set t 0
   putlog "Ok, nollasin muuttujat, haku jatkuu (jos tämä viesti tulee monta kertaa peräkkäin, ota yhteys authoriin)"
   continue
  }
  set k [rand [llength $oikea]]
  set line "[lindex $oikea $k]"
  if {[info exists sp(haekan)]} {
   if {[lsearch $sp(haekan) $line]>=0} {continue} {lappend sp(haekan) $line; break}
  } else {set sp(haekan) $line; break}
 }
 if {[info exists sp(haekannollaus)]} {incr sp(haekannollaus)} {set sp(haekannollaus) 1}
 if {$sp(haekannollaus)==$nollaus} {set sp(haekannollaus) 1; unset sp(haekan)}
 return $line
}
# sp:haediss1
proc sp:haediss {} {
 global sp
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
  "Oliko liian hapokasta?"
 }
 set nollaus [expr [llength $oikea]]
 set k [rand [llength $oikea]]
 set line "[lindex $oikea $k]"
 set t 0
 while {1} {
  incr t
  if {$t==100} {
   putlog "SANAPELI: sp:haeoikea, haku nestasi 100 kertaa, nollataan nollaaja ja haetaan uudestaa -- no prolem :)"
   putlog "\$sp(haediss): $sp(haediss)"
   putlog "\$sp(haedissnollaus) : $sp(haedissnollaus)"
   putlog "\$nollaus : $nollaus"
   set sp(haedissnollaus) 1; unset sp(haediss); set t 0
   putlog "Ok, nollasin muuttujat, haku jatkuu (jos tämä viesti tulee monta kertaa peräkkäin, ota yhteys authoriin)"
   continue
  }
  set k [rand [llength $oikea]]
  set line "[lindex $oikea $k]"
  if {[info exists sp(haediss)]} {
   if {[lsearch $sp(haediss) $line]>=0} {continue} {lappend sp(haediss) $line; break}
  } else {set sp(haediss) $line; break}
 }
 if {[info exists sp(haedissnollaus)]} {incr sp(haedissnollaus)} {set sp(haedissnollaus) 1}
 if {$sp(haedissnollaus)==$nollaus} {set sp(haedissnollaus) 1; unset sp(haediss)}
 return $line
}
proc sp:_haesana {sana} {
 global sp
 set sana [encoding convertto $sana]
 set sana [strlwr $sana]
 if {![sp:onjodb $sana]} {return 0}
 set index [lsearch -glob [split $sp(raw) \n] $sana\::*]
 if {$index} {
  set rivi [lindex [split $sp(raw) \n] $index]
  return $rivi
 } {return 0}
}
# sp:haesana1
proc sp:haesana {{sana ""}} {
 global sp sanatt
 if {$sana!=""} {return [sp:_haesana $sana]}
 if {[info exists sanatt]} {
  set report [llength [sp:onjoreport -l]]
  set sanat [llength $sp(sanalista)]
  set saaolla [expr round(($sanat-$report)/1.05)]
  set on [llength $sanatt]
  if {$on>=$saaolla} {putlog "SANAPELI: Kaikki sanat annettu, nollataan muuttuja"; unset sanatt}
 } 
 if {![info exists sp(tiedosto]} {
  set file [open $sp(tiedosto) r]
  set sp(raw) [read -nonewline $file]
  close $file
 }
 set wanha 0
 while {1} {
  if {$wanha>=100} {putlog "WANHOI SANOI TULI IHA VITUSTI LOL"; putlog "report: $report <> sanat: $sanat <> saaolla: $saaolla <> on: $on";break}
  set k [llength [split $sp(raw) \n]]
  set k [rand $k]
  set line [lindex [split $sp(raw) \n] $k]
  set sana [lindex [split $line :] 0]
  if {[sp:onjoreport $sana]!=0} {continue}
  if {[info exists sanatt]} {
   if {[lsearch $sanatt $k]>=0} {incr wanha; putlog "Wanha sana"; continue} {lappend sanatt $k; break}
  } else {set sanatt $k; break}
 }
 #putlog "SANAPELI: \$sanatt pituus: [llength $sanatt]"
 return $line
}
# sp:reg1
proc sp:reg {nick host hand chan text} {
 global sp
 #putlog "Joku reggaa -> nick: $nick -> hand: $hand -> nick2hand: [nick2hand $nick]"
 if {[nick2hand $nick]=="*"} {
  set nickform [string range $nick 0 8]
  if {[validuser $nickform]} {
   addhost $nickform [maskhost [getchanhost $nick]]
   putnotc $nick "Tunsin sinut jo aikaisemmin, mutta lisäsin hostin, voit pelata nyt sanapeliä."
   return 1
  } else {
   adduser $nick [maskhost [getchanhost $nick]]
   putnotc $nick "Olet rekisteröity, ja voit pelata nyt sanapeliä."
   set file [open $sp(tiedot) a]
   puts $file "[nick2hand $nick]:0:0:0:0:0:0:0:100:0"
   close $file
   return 2
  }
 } elseif {$host!=""} {putnotc $nick "Tunnen sinut jo nimellä $hand";
  return 0
 } else {putlog ":: Ei matchaavaa statementtiä nickille ($nick), ei lisätty, 0"; return 0}
}
# sp:korjaa1
proc sp:korjaa {nick host hand chan text} {
 global sp
 if {[info exists sp(lukko)]} {return 0}
 if {$sp(on)==0} {putnotc $nick "Sanapeli ei edes ole päällä"; return 0}
 if {[lsearch $sp(korjaajat) $nick]>=0} {putnotc $nick "Olet jo käyttänyt korjaus mahdollisuutesi."; return 0}
 incr sp(korjaajatnumero)
 lappend sp(korjaajat) $nick
 if {$sp(korjaajatnumero)>=4} {
  set sp(on) 0; set sp(kierrokset) 0; set sp(kierros) 0
  set sp(korjaajat) ""
  set sp(korjaajatnumero) ""
  putquick "PRIVMSG $chan ::: Sanapeli nollattu :: \$sp(on), \$sp(kierrokset) => 0"
 } else {
  putquick "PRIVMSG $sp(kanava) :Sanapelin nollaamiseen tarvitaan viel [expr 4 - $sp(korjaajatnumero)] henkilöä => !korjaa"
  return
 }
 return 0
}
# sp:help1
proc sp:help {nick host hand chan text} {
 global sp
 putmsg $nick "Poimin listasta yksinkertaisia sanoja, sekoitan niiden kirjainjärjestyksen täysin."
 putmsg $nick "Tässä sinä tulet kuvioihin, arvaat mikä sana on kysessä."
 putmsg $nick "Älä käytä mitään triggereitä arvaillessasi sanoja, vaan sanot vain sanan kanavalla."
 putmsg $nick "Ennen arvailemista kannattaa kirjautua sanapeliin komennolla '!reg' (kanavalla)"
 return 1
}
# sp:lukko1
proc sp:lukko {nick {chan ""} {text ""}} {
 global sp
 set text [lindex $text end]
 if {$nick=="-poista"&&$sp(lukkotimer)!=""} {
  unset sp(lukko)
  putmsg $sp(lukottaja) "Sanapeli on taas aktiivinen"
  return 0
 }
 if {($text=="off"||$text=="poista")&&$sp(lukko)} {
  if {[isop $nick $chan]||[iso $nick $chan]} {
   unset sp(lukko)
   catch {killtimer $sp(lukkotimer)}
   putnotc $nick "Lukko poistettu, lukon asettaja oli $sp(lukottaja)"
   return 0
  } else {return 0}
 }
 if {[isop $nick $chan]||[iso $nick $chan]} {
  set aika $text
  if {[string is digit $aika]||$aika==""} {
   set sp(lukko) 1
   set sp(lukottaja) $nick
   set sp(lukkotimer) [timer $aika "sp:lukko -poista"]
   qputmsg $chan ":: Sanapeli lukittu $aika\minuutiksi (lukon asettaja $nick) ::"
   putnotc $nick "Lähetän sinulle ilmoituksen kun sanapeli on taas aktiivinen"
   return 1
  } else {putnotc $nick "Anna aika minuuteissa"; return 0}
 }
}
# sp:helpp1
proc sp:helpp {nick host hand text} {
 putmsg $nick "!lisää <sana>::<jokin vihje>"
 putmsg $nick "esimerkiksi: !lisää tupakka::nikotiinia sisältävä pötkö"
 putmsg $nick "parhaiten auttanut palkitaan. (lisäykset rekisteröidään)"
 putmsg $nick "kirjoita komennot tähän privaatti chat-ikkunaan"
 return 1
}
# sp:lisaa1
proc sp:lisaa {nick host hand text} {
 global sp
 if {$nick=="-INSIDE"} {set messu 1} {set messu 0}
 set sana [strlwr [lindex [split $text :] 0]]
 set sana [encoding convertto $sana]
 set info [strlwr [lindex [split $text :] end]]
 if {$hand==""||$hand=="*"} {if {$messu} {return 1}; putmsg $nick "En tunne sinua, kirjoita !reg $sp(kanava) kanavalla"; return -1}
 if {$sp(on)==1} {if {$messu} {return 2}; putmsg $nick "Odota että pelin on ohi, lisää vasta sen jälkeen"; return 0}
 if {[llength $info]<1} {if {$messu} {return 3}; putmsg $nick "annan myös sanan merkitys -> !lisää auto::tässä on neljä pyörää"; return 0}
 if {![string match *::* [lindex [split $text] 0]]} {if {$messu} {return 4}; putmsg $nick "Erota merkitys sanasta :: merkeillä -> !lisää auto::tässä on neljä pyörää"; return 0}
 if {[sp:onjodb [lindex [split $text :] 0]]} {if {$messu} {return 5}; putmsg $nick "sana on jo lisätty, keksi uusi"; return 0}
 if {[string length $sana]<2} {if {$messu} {return 6}; putmsg $nick "Sanassa tulee olla enemmän kuin (1) kirjain"; return 0}
 if {[string length $sana]>=13} {if {$messu} {return 7}; putmsg $nick "Sanassa tulee olla vähemmän kuin (13) kirjainta"; return 0}
 if {[regexp -all [string range $sana 0 0] $sana]==[string length $sana]} {if {$messu} {return 8}; putmsg $nick "Sanan tulee muodostua eri kirjaimista."; return 0}
 if {[regexp -all : $text]>2} {if {$messu} {return 9}; putmsg $nick "Liikaa :-merkkejä, lue ohjeet uudestaan"; return 0}
 if {$info==$sana} {if {$messu} {return 10}; putmsg $nick "Vihje ei saa olla sana itsessään"; return 0}
 if {[string match *$sana* $info]} {if {$messu} {return 11}; putmsg $nick "Sana ei saa sisältyä vihjeeseen"; return 0}
 if {[lsearch "prkl lol :) :P ;) :P :D ;D :/ ;/ ^^ just joo hmm justjoo" $sana]!="-1"} {return 12}
 if {[string match ":?*" $sana]} {if {$messu} {return 13}; putmsg $nick "Sana sisältää kiellettyjä merkkejä"; return 0}
 if {[string match "hm*" $sana]} {if {$messu} {return 14}; putmsg $nick "Sana sisältää kiellettyjä sanoja"; return 0}
 if {[string match "*.*" $sana]} {if {$messu} {return 15}; putmsg $nick "Sana sisältää kiellettyjä merkkejä"; return 0}
 if {[string match "*!*" $sana]} {if {$messu} {return 16}; putmsg $nick "Sana sisältää kiellettyjä merkkejä"; return 0}
 if {[string match "*,*" $sana]} {if {$messu} {return 17}; putmsg $nick "Sana sisältää kiellettyjä merkkejä"; return 0}
 set file [open $sp(tiedosto) a]
 puts $file $text
 close $file
 lappend sp(sanalista) [lindex [split $text :] 0]
 set k [getuser $hand xtra sanat]
 if {$k==""} {
  set k 1
 } else {incr k}
 setuser $hand xtra sanat $k
 if {$messu} {return 18}
 putmsg $nick "[lindex [split $text ::] 0] lisätty. Kiitos, olet lisännyt jo $k sanaa."
 return q
}
# sp:onjodb1
proc sp:onjodb {sana} {
 global sp
 set sana [encoding convertto $sana]
 sp:refdb
 if {[lsearch [strlwr $sp(sanalista)] [strlwr $sana]]>=0} {return 1} {return 0}
}
# sp:refdb
proc sp:refdb {} {
 global sp
 set sp(sanalista) {}
 set file [open $sp(tiedosto) r]
 set sp(raw) [read -nonewline $file]
 close $file
 foreach i [split $sp(raw) \n] {
  set i [encoding convertto $i]
  lappend sp(sanalista) [lindex [split $i :] 0]
 }
 return 1
}
# sp:nohl1
proc sp:nohl {nicks chan} {
 set nohl {}
 foreach i [split $nicks] {
  if {[onchan $i $chan]} {
   set len [string length $i]
   set randchr [rand $len]
   #if {!$randchr} {set randchr 1}
   set tmp [string replace $i $randchr $randchr *]
   lappend nohl $tmp
  } else {lappend nohl $i}
 }
 return [join $nohl]
}
proc sp:round {luku desimaalit} {
 if {[string is digit $luku]||[string length [lindex [split $luku .] 1]]==$desimaalit} {return $luku}
 if {[string is digit [string map -nocase {, "" . ""} $luku]]} {
  set luku [string map {, .} $luku]
  set vasen [lindex [split $luku .] 0]
  set oikea [string range [lindex [split $luku .] 1] 0 [expr $desimaalit -1]]
  set tmp [string range [lindex [split $luku .] 1] $desimaalit $desimaalit]
  if {$tmp>=5} {incr oikea}
  set luku $vasen.$oikea
  return $luku
 }
}
proc sp:eiolearvaus {text} {
 set text [strlwr $text]
 if {[lsearch "prkl lol :) :P ;) :P :D ;D :/ ;/ ^^ just joo hmm justjoo" $text]!="-1"} {return 1}
 if {[string match ":?*" $text]} {return 1}
 if {[string match "hm*" $text]} {return 1}
 if {[string match "*.*" $text]} {return 1}
 if {[string match "*!*" $text]} {return 1}
 if {[string match "*,*" $text]} {return 1}
 return 0
}
proc sp:lastgame {nick host hand chan text} {
 global sp
 if {$sp(annalastgame)&&[strlwr $sp(kanava)]!=[strlwr $chan]} {
  if {[info exists sp(lastgame)]} {
   set aika [_duration [expr [unixtime]-$sp(lastgame)]]
   putmsg $chan ": Viimeksi pelattiin ($aika) sitten => http://noubbin.hopto.org/~botit/sanapeli/overcheck/lastgame.html :"
  } else {putmsg $chan ": Minulla ei ole tietoa milloin viime peli pelattiin => http://noubbin.hopto.org/~botit/sanapeli/overcheck/lastgame.html :"}
 } else {return 0}
}
proc _duration {seconds} {
 set tmp [string map {. ""} $seconds]
 if {![string is digit $tmp]} {return "error: ($tmp) should be _duration seconds"; return 0}
 set duration [duration $seconds]
 set duration [string map {" years" "y" " year" "y" " weeks" "w" " week" "w" " days" "d" " day" "d" hour" "h" " hours" "h" " minutes" "m" " minute" "m" " seconds" "s" second" "s"} $duration]
 set duration [string trimright $duration]
 return $duration
}
proc sp:statsdb {nick host hand chan text} {
 global sp
 set param [lindex $text 0]
 if {$param=="-pituus"||$param=="-pituudet"} {
  foreach i $sp(sanalista) {
   set g [string length $i]
   if {[info exists gedaut($g)]} {incr gedaut($g)} {set gedaut($g) 1}
  }
  set tmp ""
  foreach i [array names gedaut] {
   lappend tmp "$i $gedaut($i)"
  }
  set tmp [lsort -decreasing -integer -index 1 $tmp]
  set top ""
  set inc 0
  foreach i $tmp {
   incr inc
   set pituus [lindex $i 0]
   set osumat [lindex $i 1]
   lappend top "$inc\. $pituus\($osumat kpl)"
  }
  putmsg $chan ": Sanan pituus esiintyvyyden funktiona : [join $top] :"
  return 0
 } elseif {($param=="-lkm"||$param=="-lukumäärä"||$param=="-kpl"||$param=="-sanat"||$param=="-sanoja")} {
  putmsg $chan ": Lisättyjen sanojen lukumäärä : [llength $sp(sanalista)] :"
 }
 return 0
}
proc sp:haetip {param} {
 global sp
 if {[file exists $sp(tiedosto-tip)]} {
  if {![info exists sp(tipp)]} {set sp(tipp) ""}
  set file [open $sp(tiedosto-tip) r]
  set raw [read -nonewline $file]
  close $file
  set kpl [llength [split $raw \n]]
  if {$param>$kpl||($param<=0&&$param!="")} {return 0}
  if {[llength $sp(tipp)]>=[expr $kpl -5]} {set sp(tipp) ""}
  while {1} {
   if {[string is digit $param]&&$param!=""} {set index [expr $param -1]} {set index [rand [expr $kpl -1]]}
   if {[lsearch $sp(tipp) $index]!="-1"&&![string is digit $param]} {continue}
   set tip "[lindex [split $raw \n] $index]"
   lappend sp(tipp) $index
   break
  }
  set tipp $tip
  set tipp [string map {<rivit> "[exec cat scripts/sanapeli.tcl | wc -l]" <proc> "[exec cat scripts/sanapeli.tcl | grep proc | wc -l]" <pelaajat> $sp(viimeinensija)} $tipp]
  set tipp [string map {<boubbin> "[lindex [split [sp:haestats boubbin] :] 0]" <server> $::server} $tipp]
  return "[expr $index +1]|$kpl|[subst $tipp]"
 } else {return 0}
}
proc sp:tipoftheday {min hour day month year} {
 global sp
 if {$hour==00&&[info exists sp(tipp)]} {unset sp(tipp)}
 if {$sp(on)} {return 0}
 if {[expr [unixtime]-$sp(lastgame)]<60} {return 0}
 if {[info exists sp(odotetaanpelaajaa)]} {return 0}
 if {$min==05&&[lsearch {10 13 15 16 17 18 19 20 21 22 23 00 01 02} $hour]!="-1"} {
  set tip [sp:haetip]
  if {$tip==0} {return 0}
  set tipmin [lindex [split $tip |] 0]
  set tipmax [lindex [split $tip |] 1]
  set tipp [lindex [split $tip |] 2]
  set x 0
  foreach i [longtextout $tipp] {
   incr x
   if {$x==1} {putmsg $sp(kanava) ": Tiesitkö? : ($tipmin/$tipmax) : $i :"} {putmsg $chan "$i :"}
  }
 }
}
proc sp:tippub {nick host hand chan text} {
 global sp
 if {$sp(on)} {return 0}
 if {[expr [unixtime]-$sp(lastgame)]<60} {return 0}
 if {[info exists sp(odotetaanpelaajaa)]} {return 0}
 if {[string is digit $text]} {set param $text} {set param r}
 set tip [sp:haetip $param]
 if {$tip==0} {putmsg $chan ": Vihjeitä ei löytynt tuolla numerolla :"; return 0}
 set tipmin [lindex [split $tip |] 0]
 set tipmax [lindex [split $tip |] 1]
 set tipp [lindex [split $tip |] 2]
 set x 0
 foreach i [longtextout $tipp] {
  incr x
  if {$x==1} {putmsg $sp(kanava) ": Tiesitkö? : ($tipmin/$tipmax) : $i :"} {putmsg $chan "$i :"}
 }
}
proc sp:join {nick host hand chan} {
 if {$hand=="*"} {putnotc $nick "En tunnekkaan sinua aikaisemmin, rekisteröidy sanapeliin komennolla \002!reg\002, niin voit pelata!"; return 0}
 return 0
}
proc qputmsg {target text} {
 putquick "PRIVMSG $target :$text"
}

proc sp:topicset {nick host hand chan text} {
 global sp
 set topic ":: Sanapeli => \002$sp(komento-aloitus)\002 : Ohjeet => $sp(komento-ohjeet) : Tilastot => $sp(komento-stats-stats)/$sp(komento-stats-top10)/$sp(komento-stats-sijoitus) ::"
 putserv "TOPIC $sp(kanava) $topic"
 return 0
}

proc sp:haehex {} {
 global sp
 incr sp(hexatm) $sp(_hexjump)
 set sp(hexit) {
  #000100 #000200 #000300 #000400 #000500 #000600 #000700 #000800 #000900 #000A00 #000B00 #000C00 #000D00 #000E00 #000F00
  #001000 #001100 #001200 #001300 #001400 #001500 #001600 #001700 #001800 #001900 #001A00 #001B00 #001C00 #001D00 #001E00
  #001F00 #002000 #002100 #002200 #002300 #002400 #002500 #002600 #002700 #002800 #002900 #002A00 #002B00 #002C00 #002D00
  #002E00 #002F00 #003000 #003100 #003200 #003300 #003400 #003500 #003600 #003700 #003800 #003900 #003A00 #003B00 #003C00
  #003D00 #003E00 #003F00 #004000 #004100 #004200 #004300 #004400 #004500 #004600 #004700 #004800 #004900 #004A00 #004B00
  #004C00 #004D00 #004E00 #004F00 #005000 #005100 #005200 #005300 #005400 #005500 #005600 #005700 #005800 #005900 #005A00
  #005B00 #005C00 #005D00 #005E00 #005F00 #006000 #006100 #006200 #006300 #006400 #006500 #006600 #006700 #006800 #006900
  #006A00 #006B00 #006C00 #006D00 #006E00 #006F00 #007000 #007100 #007200 #007300 #007400 #007500 #007600 #007700 #007800
  #007900 #007A00 #007B00 #007C00 #007D00 #007E00 #007F00 #008000 #008100 #008200 #008300 #008400 #008500 #008600 #008700
  #008800 #008900 #008A00 #008B00 #008C00 #008D00 #008E00 #008F00 #009000 #009100 #009200 #009300 #009400 #009500 #009600
  #009700 #009800 #009900 #009A00 #009B00 #009C00 #009D00 #009E00 #009F00 #00A000 #00A100 #00A200 #00A300 #00A400 #00A500
  #00A600 #00A700 #00A800 #00A900 #00AA00 #00AB00 #00AC00 #00AD00 #00AE00 #00AF00 #00B000 #00B100 #00B200 #00B300 #00B400
  #00B500 #00B600 #00B700 #00B800 #00B900 #00BA00 #00BB00 #00BC00 #00BD00 #00BE00 #00BF00 #00C000 #00C100 #00C200 #00C300
  #00C400 #00C500 #00C600 #00C700 #00C800 #00C900 #00CA00 #00CB00 #00CC00 #00CD00 #00CE00 #00CF00 #00D000 #00D100 #00D200
  #00D300 #00D400 #00D500 #00D600 #00D700 #00D800 #00D900 #00DA00 #00DB00 #00DC00 #00DD00 #00DE00 #00DF00 #00E000 #00E100
  #00E200 #00E300 #00E400 #00E500 #00E600 #00E700 #00E800 #00E900 #00EA00 #00EB00 #00EC00 #00ED00 #00EE00 #00EF00 #00F000
  #00F100 #00F200 #00F300 #00F400 #00F500 #00F600 #00F700 #00F800 #00F900 #00FA00 #00FB00 #00FC00 #00FD00 #00FE00 #00FF00
 }
 set num [expr [llength $sp(hexit)]-$sp(hexatm)]
 return "[lindex $sp(hexit) $num]"
}

putlog ":: Sanapeli v1.o :: Ladattu :: boubbin #do2 @ QuakeNet.org"
