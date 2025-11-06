 ############################
#    Sanakirja versio 3.12   #
# BouBBIN #tcl.fi @ Quakenet #
 ############################

##
# FIN-ENG-FIN sanakirja, ei muuta voi sanoa ;P
# Muista conffia ne hävätkin asetukset.
##


# c0nff1.

# Scriptaa on mahdollista käyttää kahdella eri komento tyylillä:
# 1. komento1 komento2 <sana> (esim. Botin-nimi sana <sana>)
# 2. komento <sana> (esim. !sana <sana>)
# Aseta tähä tyyppi jota käytetään (joko 1 tai 2)
set sana_type "1"

# Mikäli käytät asetusta numeri yksi(1) täytä kohdan yksi tiedot.
# Jos käytät asetusta kaksi(2), täytä kohdan kaksi tiedot.
# Vaikka käytät asetusta 1, kohdassa kaksi VOI/SAA olla tekstiä.
# Vaikka käytät asetusta 2, kohdassa yksi VOI/SAA olla tekstiä.
# 1.
set sana_1 "Botti sana"
# 2.
set sana_2 "!sana"

# Mikäli seuraava asetus on yksi(1) scripta toimii jokaisella kanavalla.
# Jos määrität asetuksen kakkoseksi(2) sinun tulee lisätä +sanakirja kanava
# asetus kanavalle jotta scripta toimisi siellä. 
# (eli joko 1 tai 2)
set sana_allaud "1" 

setudef flag sanakirja
bind pubm - "#% *" sanakirja
proc sanakirja {nick uhost hand chan text} {
global sana_allaud sana_type sana_1 sana_2
 set sana_2 "[string tolower $sana_2]"
 set sana_1 "[string tolower $sana_1]"
 set 0 "[string tolower [lindex [split $text] 0]]"
 set 1 "[string tolower [lindex [split $text] 1]]"
 set 2 "[string tolower [lindex [split $text] 2]]"
 if {$sana_allaud == "2"} {
  if {[lsearch [channel info $chan] "+sanakirja"] == "-1"} { return }
 }
 if {$sana_type == "1"} {
  lappend c $0 $1; if {$c != "$sana_1"} { return }; set itse_sana "$2"
 }
 if {$sana_type == "2"} {
  if {$0 != "$sana_2"} { return }; set itse_sana "$1"
 }
 if {$sana_type != "1" && $sana_type != "2"} { putlog "VIRHE! Komento tyyppi ei ole asetettu. \"Aseta tähä tyyppi jota käytetään (joko 1 tai 2)\""; return }
 set port 80
 set urli "212.213.217.194"
 set status [catch {set sock [socket $urli $port]}]
 if {$status != 0} {
  putserv "PRIVMSG $chan :Sanakirja yhteyttä ei voitu muodostaa.."
  return 
 }
 set url "http://212.213.217.194/cgi-bin/mofind.exe/dr1?word="
 append url $itse_sana
 puts $sock "GET $url HTTP/1.0\n"
 flush $sock
 set tmp "[split [read $sock] \n]"
 close $sock
 set vastaus ""
 foreach i $tmp {
  if {[string match "*No words found*" $i]} {
   putserv "PRIVMSG $chan :Sanalle \002$itse_sana\002 ei löytynyt 
vastinetta."
   return 
  }
  if {[string match "*color=#0000ee*" $i]} {
   regsub -all {<td>|<font|color=#0000ee>} $i "" i
   regsub -all {&auml;} $i "ä" i
   regsub -all {&ouml;} $i "ö" i
   append vastaus "[string trimright "$i" " "], "
  }
 }
 set vastaus "[string trimright "$vastaus" " "]"
 set vastaus "[string trimright "$vastaus" ","]"
 putserv "PRIVMSG $chan :\002$itse_sana\002: [join $vastaus]"
}
putlog "Sanakirja 3.12 Ladattu! BouBBIN #tcl.fi @ Quakenet"
