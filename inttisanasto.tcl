 #################################################
# Inttisanasto 0.55 <> BouBBIN #tcl.fi @ QuakeNet #
 #################################################

# Aseta tähän komento jolla aloitetaan sanan etsintä (oletusarvo !intti)
set inttisanasto(trigger) "!intti"

# Aseta tähän komento jolla haluat lisätä inttisanastoon sanoja (oletusarvo !inttilisää)
set inttisanasto(lisää) "!inttilisää"

# Aseta tähän lisäyksessä käytettävä hakusanan ja merkityksen erotin (oletusarvo ::)
# Esimerkki:
## Hakusana::Merkitys
## Saada pekka::Saada jostain asiasta poistumiskieltoa
set inttisanasto(erotin) "::"

# Tähän on asetettu erotin jota käytetään .txt tiedostossa hakusanan ja merkityksen erottimena.
# ÄLÄ MUUTA TÄTÄ !!
# ÄLÄ MUUTA TÄTÄ !!
# Mikäli muutat tätä asetusta, joudut muuttamaan kaikki .txt tiedostossa olevat erottimet samanlaisiksi käsin!
# Muuten scripta ei löydä enää hakusanoja.
# ARVOKSI ON ASETETTU -> "::" ÄLÄ MUUTA SITÄ KOSKA SE ON TARPEETONTA
set inttisanasto(txterotin) "::"

# Tähän on asetettu muuttuja jota käytetään scriptassa.
# ÄLÄ MUUTA TÄTÄ !!
# ÄLÄ MUUTA TÄTÄ !!
# Arvon muuttaminen tekee sanojen lisäämisen sanastoon mahdottomaksi.
# ARVOKSI ON ASETETTU "0"
set inttisanasto(päivitetty) "0"
 
# Aseta tähän käyttäjätasot joilla haluat rajata scriptan käytön kanavilla

## Sanojen haku (oletusarvo: kaikki käyttäjät)
set inttisanasto(tasohaku) "-"
## Sanojen lisäys (oletusarvo: botin isäntä(master,+m), kanava isäntä (master,+m), m|m)
set inttisanasto(tasolisäys) "m|m"

# Aseta tähän kanavat joilla haluat käyttää skriptaa (syötä pieniä kirjaimia)
set inttisanasto(kanavat) "#do2 #carrols #intti #armeija #lomille-mars #suomi #haunted #sb32 #sme05l"

# Aseta tähän tiedoston nimi sekä polku josta haluat että botti hakee sanat
set inttisanasto(sanastotiedosto) "db/inttisanasto.txt"





 ###################################
## Älä koske ellet tiedä mitä teet ##
 ###################################


bind pub $::inttisanasto(tasohaku) $::inttisanasto(trigger) inttisanasto
bind pub $::inttisanasto(tasolisäys) $::inttisanasto(lisää) inttisanasto_lisaa

proc inttisanasto_lisaa {nimimerkki hosti hand kanava teksti} {
 if {[kanavatarkastus $kanava]} {
  global sanasto
  if {[llength $teksti] < 1} { putmsg $kanava "Virhe :: Anna hakusana sekä sen merkitys ::"; return 0 }
  if {![string match "*$::inttisanasto(erotin)*" $teksti]} { putmsg $kanava "Virhe :: Käytä hakusanan sekä sen merkityksen välissä erotinta -> \"$::inttisanasto(erotin)\" ::"; return 0 } 
  set testi "[split $teksti "::"]"
  if {[lindex $testi 2] == ""} { putmsg $kanava" "Virhe :: Anna hakusana sekä sen merkitys ::"; return 0 }
  set hakusana "[lrange [split $teksti ::] 0 0]"
  regsub -all -nocase -- {ä} "$teksti" "!!!a!!!" teksti
  regsub -all -nocase -- {ö} "$teksti" "!!!o!!!" teksti
  if {[array size sanasto]} {
   if {[sanastoetsinta "$hakusana" "1"]} {
    if {[inttisanasto_lisaaok "$teksti"]} { inttisanasto_lisaaokok "$kanava" }
   } else { putmsg $kanava "Virhe :: Hakusana on jo lisätty, mutta hakusanalle lisätty merkitys saattaa olla erilainen ::"; return 0 }
  } elseif {[sanastopaivitys "$kanava"]} {
   if {[sanastoetsinta "$hakusana" "1"]} {
    if {[inttisanasto_lisaaok "$teksti"]} { inttisanasto_lisaaokok "$kanava" }
   } else { putmsg $kanava "Virhe :: Hakusana on jo lisätty, mutta hakusanalle lisätty merkitys saattaa olla erilainen ::"; return 0 }
  } else { putmsg $kanava "Virhe :: Virhe 331, ota yhteys ylläpitäjään ::"; putlog "Inttisanastossa virhe 331"; return "0" }
 }
}

proc inttisanasto_lisaaok {teksti} {
 global inttisanasto
 set tied "[open $inttisanasto(sanastotiedosto) "CREAT WRONLY APPEND"]"
 set teksti "[string map {!!!a!!! ä !!!o!!! ö} $teksti]"
 puts $tied "$teksti"
 close $tied
 return 1
} 

proc inttisanasto_lisaaokok {kanava} {
 global inttisanasto
 putmsg $kanava "Ok :: Sana sekä sen merkitys lisätty onnistuneesti! ::"
 set inttisanasto(päivitetty) "1"
 sanastopaivitys $kanava
}

proc inttisanasto {nimimerkki hosti hand kanava teksti} {
 if {[llength $teksti] < 1} { putmsg $kanava "Virhe :: Syötä haettava sana ::"; return 0 }
 set $kanava [string tolower "$kanava"]
 if {[kanavatarkastus $kanava]} {
  global sanasto
  if {[array size sanasto]} {
   sanastoetsinta "$teksti" "$kanava"
  } elseif {[sanastopaivitys "$kanava"]} {
   sanastoetsinta "$teksti" "$kanava"
  } else { putmsg $kanava "Virhe :: Virhe 331, ota yhteys ylläpitäjään ::"; putlog "Inttisanastossa virhe 331"; return "0" }
 }
}
proc kanavatarkastus {kanava} {
 global inttisanasto
 foreach i $inttisanasto(kanavat) {
  if {$i == "$kanava"} { return 1 }
 }
 return 0
}
proc sanastopaivitys {kanava} {
  global inttisanasto sanasto
  set tied "[open $inttisanasto(sanastotiedosto) r]"
  set x 0
  if {!$inttisanasto(päivitetty)} {
   putmsg $kanava "Odota hetki, päivitän sanaston.."
  }
   set aika [unixtime]
  while {![eof $tied]} {
   set rivi "[gets $tied]"
   set hakusana "[join [string tolower [lrange "[split $rivi ::]" 0 0]]]"
   set hakusana "[string map {ä !!!a!!! ö !!!o!!!} $hakusana]"
   set hakutulos "[lrange "[split $rivi ::]" 2 end]"
   set sanasto($hakusana) "$hakutulos"
   incr x
  }
  set kulunutaika [expr [unixtime] - $aika]
  if {!$inttisanasto(päivitetty)} {
   putmsg $kanava "Sanasto päivitetty onnistuneesti. ($x Sanaa päivitetty, aikaa kului $kulunutaika sekuntia)"
  }
  close $tied
  set inttisanasto(päivitetty) "0"
  return 1
}

proc sanastoetsinta {teksti kanava} {
 global sanasto
 regsub -all -nocase -- {ä} "$teksti" "!!!a!!!" teksti
 regsub -all -nocase -- {ö} "$teksti" "!!!o!!!" teksti
 set hakutulos "[array get sanasto "[string tolower $teksti]"]"
 if {$hakutulos != ""} {
  if {$kanava == "1"} { return 0 }
  set vastaus "[join [lrange $hakutulos 1 1]]"
  set teksti "[string map {!!!a!!! ä !!!o!!! ö} $teksti]"
  putmsg $kanava "$teksti :: [join $vastaus] ::"
  return 1
 } else {
  if {$kanava == "1"} { return 1 }
  set teksti "[string map {!!!a!!! ä !!!o!!! ö} $teksti]"
  putmsg $kanava "Virhe :: Haettavaa sanaa \"$teksti\" ei löytynyt ::"; return 0 }
}

putlog "inttisanasto.tcl <> BouBBIN #tcl.fi @ QuakeNet"
