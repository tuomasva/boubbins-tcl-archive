 ##################################
#    :: Sanakirja.tcl v. 4.2 ::    #
# :: BouBBIN #tcl.fi @ QuakeNet :: #
 ##################################


# realfeedback: boubbin@daug.net
# feedback: #tcl.fi @ QuakeNet / BouBBIN

########################
#
# Vihdoin kunnon fin-eng-fin sanakirja skripti julki...
# Syy miksi en ole julkaissut uutta sanakirjaa version 3.2 :n jälkeen. On lähinnä se
# että shellistäni ei ollut mahdollisuutta yhdistää www sivustolle joka
# tarjoaa parhaat käännökset.
#
#######################
#
#
# KANNATTAA LUKEA:
#
# Sivustona toimii http://dict.homeip.net:8080/
# Laadukas sivusto tarjoaa myös pienen ongelman skriptaajille, sillä sivusto antaa
# yhden ip :n tehdä 20 kyselyä / 24h, tähän on kuitenkin sivun ylläpitäjä luonut ihanan
# pikku ominaisuuden:
#
# Kun annat palautetta sivustosta osoitteeseen http://dict.homeip.net:8080/feedback.php
# se rekisteröi ip :si ja antaa sinulle 100 kyselyä / 24h. Tämä asetus ei edes nollaudu
# vaan se muistaa ip :si.
#
# Voit itse miettiä miten saat
# lähetettyä bottisi ip :stä feedbackin :)
#
# Myös yksi aika ilkeä ominaisuus palvelussa on hackerien esto:
# mikäli käytät palvelua kaikenlaisilla ihme merkeillä kuten < % / { jne, sinut bannataan
# ja et voi käyttää sanakirjaa enää.
# Olen lisännyut scriptaa. omianisuuden joka estää käyttäjää kysymyästä sanoja joissa on erikois kirjaimia.
#
#
# - BouBBIN
#
#########################


# MUISTA CONFFATA !


# Aseta tähän kanavat joilla haluat scriptan toimivan (erotettuna välillä)
# Kaikki kirjaimet pienellä.
# Tällä hetkellä ongelmia ääkkösten (äöå) kanssa, asiaan on tulossa päivitys, joskus :P
set sanakirja(kannut) {#dev-tcl}


# Aseta tähän komento jolla palvelu toimii
set sanakirja(triggeri) "!sana"


# Aseta tähän käyttäjäflagit jotka vaaditaan uuserilta sanakirja palvelun käyttöön
# mikäli asetat flagit joksikin muiksi kuin -|- tai -
# niin ainoastaan bottiin lisätyt käyttäjät voivat käyttää palvelua.
# Flagit -|- ja - siis tekevät palvelun mahdolliseksi kaikille käyttäjille.
set sanakirja(oikat) "-|-"


# Aseta tämä asetus 1 :ksi mikäli haluat vain kanava oppien (@) käyttävän palvelua.
set sanakirja(pitaaollaopit) "0"


# Haluatko että haetut sanat tallennetaan automaattisesti tiedostoon?
# Tämä nopeuttaa sanojen hakemista HUOMATTAVASTI, ja mahdollistaa sanakirjan
# käytön niiden sanojen osalta jotka on kerran jo haettu, myös silloin kun sanakirja
# sivusto on kaatunut.
#
# HUOM!
#
# TÄMÄ ASETUS VIE SINULTA KOVALEVYTILAA.
# JOTEN KÄYTÄ SITÄ OMALLA VASTUULLA.
# TALLENNUS TAPAHTUU VAIN TEKSTINÄ, JA PERJAATTEELLA:
# 1 rivi = 1 sana (ja sanan kaikki saadut merkitykset)
#
# 900 riviä vie noin 76kt
#
# 1 = päällä (on)
# 0 = pois   (off)
set sanakirja(autotallennus) "1"


# Mikäli ylempi asetus on kohdassa 1, aseta tähän tiedosto johon haetut sanat
# tallennetaan.
set sanakirja(tiedosto) "/home/boubbin/egg/db/sanakirja.txt"


# Kun sivusto ilmoittaa että ip :stä xxx.xxx.xxx.xxx on haettu tämän päivän aikana
# maksimi määrä sanoja, sivusto estää www-haun seuraavaan päivään asti. Samoin tekee botti
# Tämän asetuksen tarkoituksena on saada botti ja sivusto nollaamaan samaa aikaa muuttujansa
# jotta www-haku on taas mahdollista.
# Varmuutta ei kuitenkaan ole siitä onko seuraava päivä kello 00:00 jälkeen, vai 24h
# kuluttua viimeisestä kyselystä.
#
# Sivuston kello ei välttämättä ole samassa ajassa kun botin kello ja täten ei resetoi
# maksimihaku muuttuujaansa, joten botin www-haku on syytä disabloida kello 01:00 asti, jolloin
# varmistetaan että sivusto on resetoinut maksimihaut kyseisestä ip :stä.
#
# Mikäli kuitenkin huomaat että sivusto ei nollaa muuttujia ennen kello 01:00 (asettamasi kellonajan jälkeen et saa www-hausta tuloksia)
# muuta tätä asetusta. Arvon muuttaminen esimerkiksi 03:00 voi vaikuttaa jo hyvinkin paljon asiaan.
#
# SYÖTÄ ARVOKSI VAIN KAKSINUMEROINEN ARVO, JOSSA ILMENEE AINOASTAAN TUNNIT:
#
# 01:00 -> 01
# 02:00 -> 02
# 03:00 -> 03
# 04:25 -> 04
# jne
# 
set sanakirja(100reset) "01"


# geturl -timeout aika (millisekuntteja)
# (oletuksena 25sec)
set sanakirja(timeout) "25000"

#####################################################################



package require http
set agent "Mozilla"
set sanakirja(address) "http://dict.homeip.net:8080/index.php"

bind pub $::sanakirja(oikat) $::sanakirja(triggeri) pub:sanakirja
bind time - "?? $::sanakirja(100reset) *" time:sanakirja

proc time:sanakirja {min tunti paiva kk vuosi} {
 global sanakirja
 set sanakirja(count) 0
 if {[info exists sanakirja(100)]} {
  if {$sanakirja(100) == 1} {
   unset sanakirja(100)
   set sanakirja(count) 0
   putlog "Sanakirja muuttuja \$sanakirja(100) resetoitu, www-haku on botin puolesta taas mahdollista."
  }
 }
}

proc sanakirja:kanavatarkastus {kanava} {
 foreach i $::sanakirja(kannut) {
  if {$i == "$kanava"} { return 1 }
 }
 return 0
}


proc pub:sanakirja {nick host handle chan args} {
  global agent sanat sanakirja eisanat
  array unset eisanat
  if {![sanakirja:kanavatarkastus "[string tolower $chan]"]} { return 0 }
  if {$sanakirja(pitaaollaopit)} {
   if {![isop $nick $chan]} { putnotc $nick "Sinulla tulee olla opit voidaksesi käyttää palvelua"; return 0 }
  }
  if {$text=="boubbin"} {putmsg $chan ": boubbin (3) : ihq,master,god"; return 0}
  if {![info exists sanakirja(count)]} { set sanakirja(count) 0 }
  array unset sanat
  if {[string length $args] < 3 || [string length $args] >= "30"} {
   set tied [open $sanakirja(tiedosto) r]
   set l 0; set x 0
   while {![eof $tied]} {
    set k [gets $tied]
    regsub -all -- {::|,} $k " " k
    incr l [llength $k]; incr x
   }
   close $tied
   putmsg $chan "Käyttö $sanakirja(triggeri) <sana> :: Sanojen tulee olla 3-30 kirjainta :: (Sanakirja databasessa $l sanaa, [expr $x -1] riviä)"
   return 1
  }  
  set sana "[lindex [split $args] 0]"
  if {![string is alpha $sana]} { putnotc $nick "Poista nuo erikoismerkit, ne aiheuttavat tämän IP :n bannaamiseen sivustolle"; return 0 }
  if {[string tolower $sana] == "boubbin"} {
   putmsg $chan "boubbin (n) :: MasterScripter, ihq, god.. jne"
   return 0
  }
  if {$sanakirja(autotallennus)} {
   set onkojo [sanakirja:onkolisatty "$sana" "-asked"] 
   if {$onkojo > "0"} {
    set tmp [lindex [split $onkojo ::] 2]
    set tmp [string map {, ", "} $tmp]
    putquick "PRIVMSG $chan :$sana ([llength $tmp]) :: $tmp"
    return 1  
   } elseif {[info exists sanakirja(100)]} {
    putmsg $chan "Kaannöksiä ei löytynyt sanalle $sana"
    return 0
   }
  }  
  append kysymys $sana  
  set formated [http::formatQuery "query" $kysymys]
  set addr ""
  append addr $sanakirja(address)
  append addr ?$formated
  set token [http::config -useragent $agent]
  set token [http::geturl $addr -timeout $sanakirja(timeout)]
  upvar #0 $token state
  if {$state(status)=="timeout"} {
   putmsg $chan "Socket timeout(8s)."
   return 0
  }
  set onjo 0; set n 0; set sanakirja(lost) 0
  regsub -all -- "ä" $sana "a" alt
  regsub -all -- "ö" $alt "o" alt
  foreach i [split $state(body) \n]  {
   putlog "$i"
   if {[string match -nocase "*Too many queries from *.*.*.*" $i]} {
    putmsg $chan "100 hakua täynnä odota huomiseen ja kokeile uudestaan. Databasessa olevia sanoja voi silti vielä hakea."
    set sanakirja(100) "1"
    return 0
   }
   if {"Connection Failed"==$i} { putmsg $chan "Connection failed."; return 0 }
   if {[string match -nocase "*Your IP * has been restricted*" $i]} { putmsg $chan "There has been too many hacking attemps from your IP"; return 0 }
   if {[string match -nocase "*You have used unallowed characters*" $i]} { putmsg $chan "Poista nuo ihmemerkit ja kokeile uudestaan"; return 0 }
   if {[string match "*no records were found for*" $i]} {
    incr sanakirja(count) 
    putmsg $chan "Kaannöksiä ei löytynyt sanalle $sana ($sanakirja(count))"
    return "0"
   }
   if {[string match -nocase "<p><b>$sana *" $i] || [string match -nocase "<p><b>$alt *" $i]} {
    incr n
    regsub -all -nocase -- {\<(.*?)>} $i " " k
    set k [lindex $k 1]
    set sanat($n) "$k"
    set onjo 1
    continue
   } elseif {$onjo} {
    set tmp {</i><br/></p><hr/>}
    if {$i == "$tmp"} { break }
    if {[string match -nocase "*</i><br/><b>*</b><i><a*" $i]||$sanakirja(lost)==1} {
     eihaettu $i
     set sanakirja(lost) 1
     continue
    } elseif {[string match -nocase "<a href=\"/index.php?query=*" $i]} {
     regsub -all -nocase -- {\<(.*?)>} $i " " i
     incr n
     set sanat($n) "$i"
     continue
    }
   }
  }
  set kaannos ""
  if {[array names sanat] == ""} { incr sanakirja(count); putmsg $chan "Kaannöksiä ei löytynyt sanalle $sana ($sanakirja(count))"; return 0 }  
  foreach i [array names sanat] {
   if {[string match "*FAQ*" $sanat($i)]} { unset sanat($i); continue }
   lappend kaannos "[string trim $sanat($i) " "],"
  }
  set kaannos [string trimright $kaannos ","]
  incr sanakirja(count)
  if {[llength $kaannos] < 1} { putmsg $chan "Virhe sanan noutamisessa. ($sanakirja(count))"; return 0 }
  putquick "PRIVMSG $chan :$sana ($n) :: [join $kaannos] :: ($sanakirja(count))"
  if {$sanakirja(autotallennus)} { sanakirja:tallenna "$sana" "$chan" }
  global eisanat
  set file [open $sanakirja(tiedosto) "CREAT WRONLY APPEND"]
  set g 0
  foreach i [array names eisanat] {
   set w [sanakirja:onkolisatty $i]
   if {$w < 1} {
    set line "$i\::[join $eisanat($i) ,]"
    puts $file $line
    incr g
   }
  }
  putlog "Sanakirja : $g xtra"
  close $file
  return 0
}



proc sanakirja:tallenna {sana chan} {
 global sanakirja sanat
 set q "[sanakirja:onkolisatty $sana]"
 if {$q < 1} {
  set tied [open $sanakirja(tiedosto) "CREAT WRONLY APPEND"]
  set trans ""
  foreach i [array names sanat] {
   lappend trans "[string trim $sanat($i) " "],"
  }
  set whattowrite [string map {" " ""} "[string trimright "$sana\::[join $trans]" ","]"]
  if {[llength [split $whattowrite ::]] < 2} {
   putlog "Virhe sanakirjassa, sivu saattaa olla down!"
   close $tied;
   putmsg $chan "Virhe sanan noutamisessa."
   return 0 
  }
  puts $tied $whattowrite
  close $tied
  return 1
 }  
}
proc sanakirja:onkolisatty {sana {param ""}} {
 global sanakirja sanat
 catch {exec grep $sana $sanakirja(tiedosto)} grep
 if {![file exists $sanakirja(tiedosto)]} { return "-1" }
 if {"$grep" == "child process exited abnormally"} { return 0 }
 if {$param == "-asked"} {
  foreach i $grep {
   if {[lindex [split $i ::] 0] == "$sana"} { return "$i"; break }
   regsub -all -- {,|::} "$i" " " i
   if {[lsearch -glob $i $sana] < 0} { continue }
   set lsearchindx "[lsearch -glob $i "*$sana*"]"
   set lauseke "[lindex $i $lsearchindx]::[string map  {" " ,} [lrange $i 0 [expr $lsearchindx - 1]]],[string map {" " ,} [lrange $i [expr $lsearchindx + 1] end]]"
   return "[string trimright $lauseke ,]"
  }
 } else {
  foreach i $grep {
   regsub -all -- {,|::} "$i" " " i
   if {[lsearch -glob $i $sana] < 0} { continue 
   } else { return 1 }
  }
  return 0
 }
}
proc eihaettu {html} {
 global sanakirja eisanat sanafound
 if {[string match -nocase "*</i><br/><b>*</b><i><a*" $html]} {
  set ht <[lindex [split $html /] 2]>
  set ml <[lindex [split $html /] 4]>
  regsub -all -- {\<(.*?)>} $ht "" ht
  regsub -all -- {\<(.*?)>} $ml "" ml
  regsub -all -- {\s} $ht "+" 1
  regsub -all -- {\s} $ml "+" 2
  set 1 [string trimright $1 +]
  if {![array exists eisanat($1)]} {
   set sanafound $1
   set eisanat($1) $2
  } else { set sanafound "" }
 } elseif {[string match -nocase "*<a href=\"/index.php?query=*" $html]&&$sanafound!=""} {
  regsub -all -- {\<(.*?)>} $html "" html
  regsub -all -- {\s} $html "+" html
  set html [string trimright $html +]
  lappend eisanat($sanafound) "$html"
 }
}

putlog "Sanakirja 4.2 By BouBBIN #tcl.fi @ QuakeNet, ladattu!"
putlog "- Komennolla $::sanakirja(triggeri) <sana>"

