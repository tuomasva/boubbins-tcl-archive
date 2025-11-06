bind pub - !matka pub:matka
bind pub - !välimatkat pub:matka
bind pub - !välimatka pub:matka

set matka(kanavat) ""

############################################################################

proc pub:matka {nick uhost hand chan text} {
 global matka
 set 1 [lindex [split $text] 0]
 if {$1=="humala"||$1=="känni"||$1=="jurri"||$1=="leka"} {
  putmsg $chan ":: Välimatka ($1) - (sammuminen) on 24kaljaa, matka-aika 8hrs 1mins @ 1plo/min ::"
  return 0
 }
 if {[llength $text]!=2&&[llength $text]!=3} {putnotc $nick "Käyttö !matka <lähtö> <määränpää> ?nopeus?"; return 0}
 if {($matka(kanavat)==""||[lsearch -exact $matka(kanavat) [strlwer $chan]]>0)} {
  set tmp [getmatka $text]
  if {$tmp=="-1"} {putmsg $chan "$nick: mihin olet menossa?"; return 0}
  if {$tmp=="-2"} {putmsg $chan "$nick: toinen tai molemmat paikkakunnat ovat virheellisiä"; return 0}
  if {$tmp=="-3"} {putmsg $chan "$nick: virhe haettaessa tietoja."; return 0}
  if {$tmp=="-4"} {putmsg $chan "$nick: nopeus oltava maksimissaan 989km/h"; return 0}
  if {$tmp=="-5"} {putmsg $chan "$nick: virheellinen nopeus, oltava kokonaisluku"; return 0}
  if {[llength $tmp]!=5} {putmsg $chan "$nick: virhe saaduissa tiedoissa => \"$tmp\""; return 0}
  set lahto [lindex $tmp 0]
  set loppu [lindex $tmp 1]
  set speed [lindex $tmp 2]
  set pitus [lindex $tmp 3]
  set maika [string map {" " ""} [lindex $tmp 4]]
  putmsg $chan ":: Välimatka ($lahto) - ($loppu) on $pitus\km, matka-aika $maika @ $speed\km/h ::"
 }
 return 0
}

proc getmatka {text} {
 set text [encoding convertto $text]
 set 1 [encoding convertto [ekaisol [lindex [split $text] 0]]]
 set 2 [encoding convertto [ekaisol [lindex [split $text] 1]]]
 set nopeus [lindex [split $text] 2]
 if {$nopeus==""} {set nopeus 80}
 if {$nopeus>"989"} {return "-4"}
 if {![string is integer $nopeus]} {return "-5"}
 if {$1==$2} {
  return "-1"
 }
 if {$1=="Heinola"} {append 1 " (yhdistetty)"}
 if {$1=="Porvoo"} {append 1 " (yhdistetty)"}
 if {$1=="Lohja"} {append 1 " (yhdistetty)"}
 if {$1=="Suomussalmi"} {append 1 ", kko."}
 if {$1=="Utsjoki"} {append 1 ", Utsjoki"}
 if {$1=="Värtsilä"} {append 1 " kko"}
 if {$2=="Heinola"} {append 2 " (yhdistetty)"}
 if {$2=="Porvoo"} {append 2 " (yhdistetty)"}
 if {$2=="Lohja"} {append 2 " (yhdistetty)"}
 if {$2=="Suomussalmi"} {append 2 ", kko."}
 if {$2=="Utsjoki"} {append 2 ", Utsjoki"}
 if {$2=="Värtsilä"} {append 2 " kko"}
 array set towns {
 	"Kaaresuvanto" "Enontekiö, Kaaresuvanto"
 	"Kilpisjärvi" "Enontekiö, Kilpisjärvi"
	"Kivilompolo" "Enontekiö, Kivilompolo"
	"Palojoensuu" "Enontekiö, Palojoensuu"
	"Inari" "Inari kko"
	"Ivalo" "Inari, Ivalo"
	"Näätämö" "Inari, Näätämö"
	"Raja-jooseppi" "Inari, Raja-Jooseppi"
	"Repojoki" "Inari, Repojoki"
	"Säynätsalo" "Jyväskylä, Säynätsalo"
	"Palokka" "Jyväskylän mlk, Palokka"
	"Tikkakoski" "Jyväskylän mlk, Tikkakoski"
	"Vaajakoski" "Jyväskylän mlk, Vaajakoski"
	"Kaipola" "Jämsä, Kaipola"
	"Haapamäki" "Keuruu, Haapamäki"
	"Vartius" "Kuhmo, Vartius, raja"
	"Riistavesi" "Kuopio, Riistavesi"
	"Nuijamaa" "Lappeenranta, Nuijamaa"
	"Lappi" "Lappi tl"
	"Lievestuore" "Laukaa, Lievestuore"
	"Koli" "Lieksa, Koli"
	"Otava" "Mikkeli, Otava"
	"Raippaluoto" "Mustasaari, Raippaluoto"
	"Meri-pori" "Pori, Meri-Pori"
	"Meltaus" "Rovaniemen mlk, Meltaus"
	"Pirttikoski" "Rovaniemen mlk, Pirttikoski"
	"Vuojärvi" "Sodankylä, Vuojärvi"
	"Vuotso" "Sodankylä, Vuotso"
	"Sukeva" "Sonkajärvi, Sukeva"
	"Ämmänsaari" "Suomussalmi, Ämmänsaari"
	"Tenhola" "Tammisaari, Tenhola"
	"Tuuri" "Töysä, Tuuri"
	"Karigasniemi" "Utsjoki, Karigasniemi"
	"Nuorgam" "Utsjoki, Nuorgam"
	"Kalanti" "Uusikaupunki, Kalanti"
	"Vaalimaa" "Virolahti, Vaalimaa, raja"
	"Niirala" "Värtsilä, Niirala, raja"
	"Konginkangas" "Äänekoski, Konginkangas"
 }
 foreach {x1 x2} [array get towns] {
  if {$1==$x1} { set 1 $x2 }
  if {$2==$x1} { set 2 $x2 }
 }
 set 1 [encoding convertto $1]
 set 2 [encoding convertto $2]
 if {$nopeus==""} {set nopeus 80}
 set url "http://alk.tiehallinto.fi/cgi-bin/pq9.cgi"
 set type "application/x-www-form-urlencoded"
 set query [http::formatQuery MISTÄ $1 MIHIN $2 NOPEUS $nopeus] 
 set token [http::config -useragent Mozilla]
 putlog "$url <> $query"
 set query "MIST%c3%84=$1&MIHIN=$2&NOPEUS=$nopeus"
 set token [http::geturl $url -query $query -timeout 7000]
 upvar #0 $token state
 if {$state(status)=="timeout"} {
  putlog "matka.tcl : sivusto ei vastaa.. (7s)"
  putmsg $chan "Sivusto ei vastaa (7s), yritä uudelleen."
  return 0
 }
 foreach i [split $state(body) \n] {
  if {[string match -nocase "*välimatka on 0 km*" $i]} {return "-2"}
  if {[string match -nocase "*ajoaika  on 0 min*" $i]} {return "-2"}
  if {[string match -nocase "*välimatka on * km*" $i]} {set valimatka [lindex [split $i] end-1]; continue}
  if {[string match -nocase "*ajoaika on * min*" $i]} {set matkaaika [lrange [split $i] 3 end]; break}  
 }
 if {[info exists valimatka]&&[info exists matkaaika]} {
  return "{$1} {$2} {$nopeus} {$valimatka} {$matkaaika}"
 } else {return "-3"}
}

