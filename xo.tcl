#########################
# Title   :	Xo.tcl  #
# Version :	0.21    #
# Author  :	BouBBIN #
#########################

#############################################################################################################
#           
#          < Xo.tcl 0.21 >
#
#    (ERITTÄIN aikainen beta versio)
#
#
# Paskan jauhantaa:
#
# Lisää useita ERITTÄIN hyödyllisiä kanavalla käytettäviä
# komentoa eggdrop bottiin.
#
# Paljas asennettu eggdrop EI ole kovin "nopea" käyttöinen, se vaatii vähintään
# avoinna olevan partylinen (DCC/CTCP chat/telnet) antaakseen käyttäjälleen mahdollisuuden
# käyttää botin komentoja, eli siis eggdrop ei tiedä kanavalla sanottavia (public) komentoja
# perus "seen" komennon lisäksi.
#
# Se että saat botin antamaan sinulle opit kanavalla, vaatii jo vähintään ~30 :n sekunnin 
# session, kun tällä scriptillä oppien saamiseen menee alle sekuntti. Ja huom. että kyse
# on VAIN opeista, uuden kanava bannin lisääminen vaatii jo vähintään ~1min :n session
# mikäli kyseessä on aloittelija, scriptalla lisäät sen parissa sekunnissa.
#
# Lisäksi kaikkien mielestä eggdropin partyline EI ole helppokäyttöinen, niinkun se ei olekkaan
# jos siellä ensimmäistä kertaa olet, käyttämällä tätä scriptaa saat hoidettua tärkeimpiä perus-
# toimintoa eggdropissa kanavalle annettavilla komennoilla, eli siis ilman eggdropin omaa partylineä.
#
# Löydät varmasti samankaltaisia scriptoja internetistä USEITA, mutta et suomeksi. Itseasiassa
# eteeni ei ole tullut ainuttakaan suomenkielelle käännettyä TCL scriptaa joka omaisi saman verran, tai edes
# melkein saman verran jokapäiväisiä ja tarpeellisia (public)komentoja kuin tämä.
#
# En sanoisi että tämäkään scripta on helppokäyttöinen aluksi, mutta ainakin se säästää PALJON aikaa. 
# Tosin mukana on hyvä(ainakin omasta mielestäni :P) apua-osuus, jossa on kerrottu kaikki scriptan
# komennot, ja vaikeimmista niistä näytetty esimerkki.
#
# (yllä olevan tesktin kirjoittaminen vaati: 3 tupakkaa, kaksi pulloa keskiolutta, sekä jakomielitaudin)
#
###########################################################################################################

###########################################################################################################
#
#
# Komennot:
#
# 'Botti op' 
# 
#    Ylläoleva rivi ilman '-merkkejä antaa opit rivin kirjoittajalle VAIN jos hänellä on oikeudet oppiin.
#    Komento EI oppaa muita kun sen joka komennon kirjoittaa. Perusformaatti siis on 'Botti op*' mutta op sanan
#    jälkeen oleva teksti ei vaikuta mihinkään, joten voit lisätä vaikka haluamasi kommentin op sana jälkeen esim:
#    'Botti oppaa tai mä itken'
#    'Botti op tai kuol3'
#    'Botti op'
#
# 'Botti voice'
#
#    Sama idea kun yllläolevassa mutta komento on voicen saantia varten. ja voice sana jälkeen voit lisätä
#    haluamasi kommenttin, mutta se ei ole pakollinen.
#
# 'Botti dop'
# 'Botti deop'
#
#    Sama komento kahdella eri tavalla, toiimi aivan kuten kaksi edellistäkin mutta poistaa oppisi.
#
# 'Botti devoice'
# 'Botti dev'
#
#    Sama komento kahdella eri tavalla, toimii aivan kuten edellisetkin mutta poistaa voicesi.
#
# 'Botti mode <mode>'
#
#    Asettaa kanavalle annetun kanava <mode> :n
#    esimerkkejä:
#    'Botti mode +nt'
#    'Botti mode +o jaakko'
#
# 'Botti kick <nimi> <syy>'
#
#    Potkii <nimi> henkilön annetulla <syy> :llä kanavalta. Syytä ei ole pakko antaa.
#
# 'Botti ban <nimi/host> <aika> <syy>'
#
#    Mikäli annettu <nimi> on kanavalla hänet bannataan <aika> minuutiksi annetulla <syy> :llä.
#    Jos annettu <nimi> ei ole kanavalla botti lukee sen hostiksi (esim. *!jaakko@*.kolumbus.fi) ja asettaa
#    annetun hostin banniin <aika> minuutiksi syynä <syy>, tässä tapauksessa <syy> on harvemmin annettu, varsinkin
#    jos bannin kesto on vain muutamia minuutteja, mutta jos joku poistaa bannin ja hostin omaava henkilö tulee
#    kanavalle botti aktivoi bannin ja potkii henkilön syynä <syy>. 
#    esimerkkejä:
#    'Botti ban BouBBIN 5 5min ban olit peelo.'
#    'Botti ban Jaakko^ 0 Lopeta floodaaminen, permbanned.'
#    'Botti ban *!jaakko@*.kolumbus.fi 120 Kahden tunnin ban, mainostamisesta.'
#
# 'Botti permban <hosti> <syy>'
#
#    Luo suoran permbannin annetulle <host> :lle syynä <syy>. Voi käyttää myös 'ban' komentoa permbannin asettamiseen
#    mutta tämä komento tekee sen suoraan.
#    esimerkkejä:
#    'Botti permban *!*@*.de This channel does not support germans. die.'
#
# 'Botti kuka on <nimi>'
# 'Botti kuka olen'
#
#    Kertoo onko <nimi> lisätty bottin, ja jos on kertoo <nimi> henkilön oikeudet kanavalla.
#    esimerkkejä:
#    'Botti kuka on BouBBIN'
#    'Botti kuka olen'
#
# 'Botti listaa <taso>'
#
#    Kertoo kaikki nimet jotka ovat lisätty oikeuksilla <taso>. Tuettuja tasoja ovat:
#    ystävät, opit, voicet, isännät ja omistajat
#    esimerkkejä:
#    'Botti listaa opit'
#    'Botti listaa isännät'
#
# 'Botti poista <permban/käyttäjä> <host/nimi>'
#
#    Poistaa joko käyttäjän tai permbannin kanavalta.
#    esimerkkejä:
#    'Botti poista käyttäjä Jaakko'
#    'Botti poista permban *!*@*.de'
#
# 'Botti lisää <nimi> <taso>'
#
#    Mikäli <nimi> on kanavalla hänet lisätään oikeuksilla <taso>, Tuettuja tasoja ovat:
#    f = ystävä, v = voice, o = op, m = isäntä, n = omistaja 
#    (ylläolevat tasot ovat useimmiten käytetyt, mutta scripta tukee kaikkia eggdropin flageja)
#    Beta versiosta johtuen ainoastaan kanava omistaja (+n) voi käyttää komentoa.
#    esimerkkejä:
#    'Botti lisää jaakko fov'
#    'Botti lisää boubbin nmofv'
#    'Botti lisää antti f'     
#
# 'Botti sano <teksti>'
#
#    Sanoo annetun <teksti> :n kanavalla.
#
# 'Botti action <teksti>'
#
#    Tekee actionin (/me) annetulla <teskti> :llä.
#
# 'Botti info'
#
#    Kertoo tietoja botista
#
#
#######################################################################################################


#######################################################################################################
#
#
# Asetukset:
# (beta versiosta johtuen ERITTÄIN suppeat)
#
# Flood asetukset toimivat VAIN jos kanavalle on asetettu flood-rajat ja asetat allaolevan
# asetuksen päälle.
# Mikäli haluat että botti bannaa floodaajat, aseta tämä 1 :ksi
set xo_flood_ret "0"

# Aseta tähän syy miksi käyttäjä lentää ulos floodauksen takia (normaali kanava flood)
set xo_flood_pub "flooding, go fuck youself"

# Aseta tähän syy miksi käyttäjä lentää ulos CTCP-floodauksen takia.
set xo_flood_ctcp "CTCP abuser, go fuck youself. permbanned."

# Aseta tähän syy miksi käyttäjä lentää ulos join-floodin takia.
set xo_flood_join "join flood. go fuck yourself. permbanned."

# Aseta tähän aika minuuteissa kauanko normaali flood banni on voimassa. 0 on permban
set xo_flood_pub_t "5"

# Aseta tähän aika minuuteissa kauanko CTCP flood banni on voimassa. 0 on permban
set xo_flood_ctcp_t "0"

# Aseta tähän aika minuuteissa kauanko join flood banni on voimassa. 0 on permban
set xo_flood_join_t "0"

##############################################################################################


#####
####
###
# ÄLÄ KOSKE ALLAOLEVIIN, ELLET TIEDÄ MITÄ TEET!
###
####
#####

setudef int xo_tunnistus
bind flud - * xo:flood
bind pubm - "#% *" xo:cores

proc xo:flood {nick host hand type chan} {
 global xo_flood_pub xo_flood_ctcp xo_flood_join xo_flood_ret
 global xo_flood_pub_t xo_flood_ctcp_t xo_flood_join_t
 if {!$xo_flood_ret} { return 0 }
 if {![matchattr $hand f|f $chan]} {
  if {$type == "pub"} {
   newchanban $chan [maskhost [getchanhost $nick]] Bot [join $xo_flood_pub] $xo_flood_pub_t none
  } elseif {$type == "ctcp"} {
   newchanban $chan [maskhost [getchanhost $nick]] Bot [join $xo_flood_ctcp] $xo_flood_ctcp_t none
  } elseif {$type == "join"} {
   newchanban $chan [maskhost [getchanhost $nick]] Bot [join $xo_flood_join] $xo_flood_join_t none
  }
 }
 return 1
}
proc xo:cores {nick host hand chan text} {
 if {![isbotnick [lindex [split $text] 0]]} { return }
 set 1 "[string tolower [lindex [split $text] 1]]"
 set 2 "[string tolower [lindex [split $text] 2]]"
 set 3 "[string tolower [lindex [split $text] 3]]"
 set 4 "[string tolower [lindex [split $text] 4]]"
 set 5 "[string tolower [lindex [split $text] 5]]"
 if {[string match "op*" $1]} {
  if {[matchattr $hand o|o $chan]} {
   putquick "MODE $chan +o $nick"; return
  } else { putserv "NOTICE $nick :Sinulla ei ole oikeuksia käyttää komentoa."; return }
 } elseif {[string match "d*op*" $1]} {
  if {[matchattr $hand o|o $chan]||[isop $nick $chan]} {
   putquick "MODE $chan -o $nick"; return
  } else { putserv "NOTICE $nick :Sinulla ei ole oikeuksia käyttää komentoa."; return }
 }
 if {[string match "voice*" $1]} {
  if {[matchattr $hand o|o $chan]||[matchattr $hand v|v $chan]} {
   putquick "MODE $chan +v $nick"; return
  } else { putserv "NOTICE $nick :Sinulla ei ole oikeuksia käyttää komentoa."; return }
 } 
 if {[string match "dev*" $1]} {
  if {[matchattr $hand o|o $chan] || [matchattr $hand v|v $chan]||[isvoice $nick $chan]} {
   putquick "MODE $chan -v $nick"; return
  } else { putserv "NOTICE $nick :Sinulla ei ole oikeuksia käyttää komentoa."; return }
 }
 if {[string match "kick*" $1]} {
  if {[matchattr $hand o|o $chan]||[isop $nick $chan]} {
   if {[onchan $2 $chan]} {
    putquick "KICK $chan $2 :[join [lrange [split $text] 3 end]]"
   }
  } else { putserv "NOTICE $nick :Sinulla ei ole oikeuksia käyttää komentoa."; return }
 } 
 if {[string match "ban*" $1]&&(($1!="baninfo")&&($1!="binfo"))} {
  if {[matchattr $hand o|o $chan]||[isop $nick $chan]} {
   if {[onchan $2 $chan]} {
    newchanban $chan [maskhost [getchanhost $2]] $nick "[join [lrange [split $text] 3 end]] (3h ban)" 180
   } else { 
    newchanban $chan $2 $nick "[join [lrange [split $text] 3 end]] (3h ban)" 180
   }
  } else { putserv "NOTICE $nick :Sinulla ei ole oikeuksia käytää komentoa."; return }
 }
 if {$1 == "permban"} {
  if {[matchattr $hand o|o $chan]||[isop $nick $chan]} {
   if {[onchan $2 $chan]} {
    newchanban $chan [maskhost [getchanhost $2]] $nick "[join [lrange [split $text] 3 end]]" 0 none
    set bmask "[maskhost [getchanhost $2]]"
    putserv "NOTICE $nick :Host ($bmask) lisätty permban listaan."
    return
   } else {
    if {[ispermban $2 $chan]} {
     putserv "NOTICE $nick :Permbanni on jo lisätty."; return
    }
    newchanban $chan [join $2] $nick "[join [lrange [split $text] 3 end]]" 0 none
    set bmask "[join $2]"
    putserv "NOTICE $nick :Host ($bmask) lisätty permban listaan."
    return
   }
  } else { putserv "NOTICE $nick :Sinulla ei ole oikeuksia käytää komentoa."; return } 
 }
 if {$1 == "mode"} {
  if {[isop $nick $chan] || [matchattr $hand o|o $chan]} {
   putquick "MODE $chan [join [lrange [split $text] 2 end]]"; return
  } else { putserv "NOTICE $nick :Sinulla ei ole oikeuksia käyttää komentoa."; return }
 }
 if {$1 == "kuka"} {
  if {$2 == "olen"} {
   if {[nick2hand $nick] == "*"} {
    putserv "PRIVMSG $chan :$nick En tunne sinua."; return
   } else {
    set oikat "[lindex [split [chattr $hand $chan] |] 1]"
    if {[getuser $hand pass] != ""} {
     set passu "Olet asettanut salasanan."
    } else { set passu "Et ole asettanut salasanaa." } 
    if {[string range [chattr [nick2hand $nick] $chan] end end] == "-"} {
     set m_g "[lindex [split [chattr $hand $chan] |] 0]"
     putserv "PRIVMSG $chan :Sinä olet $hand, en tunne sinua täällä ($m_g). $passu"; return
    }
    if {[matchattr $hand |n $chan]} {
     putserv "PRIVMSG $chan :Sinä olet $hand, ja olet kanava omistaja ($oikat). $passu" 
     return
    }
    if {[matchattr $hand |m $chan]} {
     putserv "PRIVMSG $chan :Sinä olet $hand, ja olet kanava isäntä ($oikat). $passu"
     return
    }
    if {[matchattr $hand |o $chan]} {
     putserv "PRIVMSG $chan :Sinä olet $hand, ja olet kanava op ($oikat). $passu"
     return
    }
    if {[matchattr $hand |v $chan]} {
     putserv "PRIVMSG $chan :Sinä olet $hand, ja olet kanava voice ($oikat). $passu"
     return
    }
    if {[matchattr $hand |f $chan]} {
     putserv "PRIVMSG $chan :Sinä olet $hand, ja olet ystävä ($oikat). $passu"
     return
    }
   }
  }
  if {$2=="olet"} {putmsg $chan "$nick: olen jumalasi"; return 0}
  if {$2 == "on"} {
   if {[isbotnick $3]} { putserv "PRIVMSG $chan :Olen jumalasi."; return }
   if {$3 == ""} { 
    return
   } else {
    if {[onchan $3 $chan]} {
     if {[nick2hand $3] == "*"} {
      putserv "PRIVMSG $chan :En tunne häntä."; return
     }
     set oikat "[lindex [split [chattr [nick2hand $3] $chan] |] 1]"
     if {[getuser [nick2hand $3] pass] != ""} {
      set passu "Hän on asettanut salasanan."
     } else { set passu "Hän ei ole asettanut salasanaa." }
     if {[string range [chattr [nick2hand $3] $chan] end end] == "-"} {
      set m_g "[lindex [split [chattr [nick2hand $3] $chan] |] 0]"
      putserv "PRIVMSG $chan :$3 on [nick2hand $3], mutta ei tunnettu täällä ($m_g). $passu"; return
     }
     if {[matchattr [nick2hand $3] |n $chan]} {
      putserv "PRIVMSG $chan :$3 on [nick2hand $3], ja hän on kanava omistaja ($oikat). $passu"; return 
     }
     if {[matchattr [nick2hand $3] |m $chan]} {
      putserv "PRIVMSG $chan :$3 on [nick2hand $3], ja hän on kanava isäntä ($oikat). $passu"; return
     }
     if {[matchattr [nick2hand $3] |o $chan]} {
      putserv "PRIVMSG $chan :$3 on [nick2hand $3], ja hän on kanava op ($oikat). $passu"; return
     }
     if {[matchattr [nick2hand $3] |v $chan]} {
      putserv "PRIVMSG $chan :$3 on [nick2hand $3], ja hän on kanava voice ($oikat). $passu"; return
     }
     if {[matchattr [nick2hand $3] |f $chan]} {
      putserv "PRIVMSG $chan :$3 on [nick2hand $3], ja hän on ystävä ($oikat). $passu"; return
     } else { putserv "PRIVMSG $chan :$3 on [nick2hand $3] ($oikat). $passu"; return }
    } else {
     if {![validuser $3]} {
      putserv "PRIVMSG $chan :En tunne häntä."; return
     }
     if {[getuser $3 pass] != ""} {
      set passu "Hän on asettanut salasanan."
     } else { set passu "Hän ei ole asettanut salasanaa." }
     set oikat "[lindex [split [chattr $3 $chan] |] 1]"
     if {[string range [chattr $3 $chan] end end] == "-"} {
      set m_g "[lindex [split [chattr $3 $chan] |] 0]"
      putserv "PRIVMSG $chan :$3 ei ole ei tunnettu täällä ($m_g). $passu"; return
     } 
     if {[matchattr $3 |n $chan]} {
      putserv "PRIVMSG $chan :$3 on kanava omistaja ($oikat). $passu"; return
     }
     if {[matchattr $3 |m $chan]} {
      putserv "PRIVMSG $chan :$3 on kanava isäntä ($oikat). $passu"; return
     }
     if {[matchattr $3 |o $chan]} {
      putserv "PRIVMSG $chan :$3 on kanava op ($oikat). $passu"; return
     }
     if {[matchattr $3 |v $chan]} {
      putserv "PRIVMSG $chan :$3 on kanava voice ($oikat). $passu"; return
     }
     if {[matchattr $3 |f $chan]} {
      putserv "PRIVMSG $chan :$3 on ystävä ($oikat). $passu"; return
     }
    }
   }
  } 
 }
 regsub -all -- {ä} "$1" "a" 1a
 if {$1a == "lisaa"} {
  if {[onchan $2 $chan]} {
   if {[matchattr $hand m|m $chan]} {
    if {[string is alpha "$3"]} {
     if {[nick2hand $2] == "*"} {
      if {![adduser $2 [maskhost [getchanhost $2]]]} {
       setuser [string range $2 0 8] hosts [maskhost [getchanhost $2]]
      }
      chattr [nick2hand $2] |$3 $chan
      if {[matchattr [nick2hand $2] |$3 $chan]} {
       putserv "PRIVMSG $chan :Hänet on lisätty oikeuksilla \"$3\""
       return
      } else { putserv "NOTICE $nick :VIRHE! henkilö ei ole lisätty annetuilla oikeuksilla"; return }
     } else {
      if {[matchattr [nick2hand $2] |$3 $chan]} {
       set oikat "[lindex [split [chattr [nick2hand $2] $chan] |] 1]"
       chattr [nick2hand $2] |$3 $chan
       putserv "PRIVMSG $chan :Käyttäjän oikeudet päivitetty ($oikat) -> ($3)" 
       return
      } else {
       set oikat "[lindex [split [chattr [nick2hand $2] $chan] |] 1]"
       chattr [nick2hand $2] |$3 $chan
       if {[matchattr [nick2hand $2] |$3 $chan]} {
        putserv "PRIVMSG $chan :Käyttäjän oikeudet päivitetty ($oikat) -> ($3)"
        return
       } else { putserv "NOTICE $nick :VIRHE! henkilö ei ole lisätty annetuilla oikeuksilla"; return }
      }
     }
    } else { putserv "NOTICE $nick :Annettavat oikeudet voivat olla VAIN aakkosia."; return }
   } else { putserv "NOTICE $nick :Sinulla ei ole oikeuksia käyttää komentoa."; return }
  } else { putserv "NOTICE $nick :Hän ei ole kanavalla."; return }
 }
 if {$1 == "muuta"} {
  if {[matchattr $hand m|m $chan]} {
   if {![validuser $2]} {
    putserv "NOTICE $nick :Henkilöä ei ole."
   } else {
    chattr $2 |$3 $chan
    if {[matchattr $2 |$3 $chan]} {
     putserv "PRIVMSG $chan :Lisätty henkilölle oikeudet \"$3\""
     return
    } else { putserv "NOTICE $nick :VIRHE! Käyttjän oikeuksia ei lisätty."; return }
   }
  } else { putserv "NOTICE $nick :Sinulla ei ole oikeuksia käyttää komentoa."; return } 
 }
 if {$1 == "sano"} {
  if {[matchattr $hand o|o $chan]} {
   putserv "PRIVMSG $chan :[join [lrange [split $text] 2 end]]"
  } else { putserv "NOTICE $nick :Sinulla ei ole oikeuksia käyttää komentoa."; return }
 }
 if {$1 == "action"} {
  if {[matchattr $hand o|o $chan]} {
   putserv "PRIVMSG $chan :\001ACTION [join [lrange [split $text] 2 end]]"
  } else { putserv "NOTICE $nick :Sinulla ei ole oikeuksia käyttää komentoa."; return }
 }
 if {$1 == "listaa"} {
  if {[matchattr $hand v|v $chan] || [matchattr $hand o|o $chan]} {
   if {$2 == "tunnetut"} {
    foreach i [userlist |abcdefghijklmnopqrstuvxyzo $chan] {
     set tmp [lindex [split [chattr $i $chan] |] 1] 
     lappend k :: $i\($tmp)
    }
    if {![info exists k]} {
     putserv "PRIVMSG $chan :En tunne ketään tältä kanavalta."; return
    } else { putserv "PRIVMSG $chan :[join $k] ::" }
    return
   }
   if {$2 == "opit"} {
    foreach i [userlist |o $chan] {
     set tmp [lindex [split [chattr $i $chan] |] 1]
     if {![matchattr $i |m $chan]} {
      lappend k :: $i\($tmp)
     }
    }
    if {![info exists k]} {
     putserv "PRIVMSG $chan :Kanavalle ei ole lisätty oppeja."; return
    } else { putserv "PRIVMSG $chan :[join $k] ::" }
    return
   }
   if {$2 == "voicet"} {
    foreach i [userlist |v $chan] {
     set tmp [lindex [split [chattr $i $chan] |] 1]
     if {![matchattr $i |o $chan]} {
      lappend k :: $i\($tmp)
     }
    }
    if {![info exists k]} {
     putserv "PRIVMSG $chan :Kanavalle ei ole lisätty voiceja."; return
    } else { putserv "PRIVMSG $chan :[join $k] ::" }
    return
   }
   regsub -all -- {ä} $2 "a" 2h
   if {$2h == "isannat"} {
    foreach i [userlist |m $chan] {
     set tmp [lindex [split [chattr $i $chan] |] 1]
     if {![matchattr $i |n $chan]} {
      lappend k :: $i\($tmp)
     }
    }
    if {![info exists k]} {
     putserv "PRIVMSG $chan :Kanavalle ei ole lisätty isäntiä."; return
    } else { putserv "PRIVMSG $chan :[join $k] ::" }
    return
   }
   if {$2 == "omistajat"} {
    foreach i [userlist |n $chan] {
     set tmp [lindex [split [chattr $i $chan] |] 1]
     lappend k :: $i\($tmp)
    }
    if {![info exists k]} {
     putserv "PRIVMSG $chan :Kanavalle ei ole lisätty omistajia."; return
    } else { putserv "PRIVMSG $chan :[join $k] ::" }
    return
   }
   regsub -all -- {ä} "$2" "a" 2a
   if {$2a == "ystavat"} {
    foreach i [userlist |f $chan] {
     set tmp [lindex [split [chattr $i $chan] |] 1]
     if {![matchattr $i |o $chan] && ![matchattr $i |v $chan]} {
      lappend k :: $i\($tmp)
     }
    }
    if {![info exist k]} { set k "Kanavalle ei ole lisätty ystäviä." }
    putserv "PRIVMSG $chan :$k"
    return
   }
  }
 }
 if {$1 == "poista"} {
  if {![isop $nick $chan]&&![matchattr $hand o|o $chan]} {
   return 0
  } else {
   if {$2 == "permban"||$2=="permbanni"} {
    if {[isban $3 $chan]} {
     if {![ispermban $3 $chan]} {
      putserv "NOTICE $nick :Banni löytyi, mutta se ei ole permban."; return
     } else {
      killchanban $chan $3
      if {![ispermban $3 $chan]} {
       putserv "NOTICE $nick :Permban $3 poistettu."; return 
      } else { putserv "NOTICE $nick :VIRHE! Permbannia ei poistettu."; return } 
     }
    } else { putserv "NOTICE $nick :Bannia $3 ei ole."; return }
   }
   regsub -all -- {ä} $2 "a" 2a
   if {$2a == "kayttaja"} {
    if {[onchan $3 $chan]} {
     if {[nick2hand $3] == "*"} {
      putserv "NOTICE $nick :$3 ei ole tunnistettu käyttäjä."; return 
     } else {
      set k_o "[lindex [split [chattr [nick2hand $3] $chan] |] 1]"
      if {$k_o == "-"} {
       putserv "NOTICE $nick :Käyttäjä $3 on tunnistettu, mutta ei tällä kanavalla."; return
      } else {
       chattr [nick2hand $3] |-$k_o $chan
       if {[lindex [split [chattr [nick2hand $3] $chan] |] 1] == "-"} {
        putserv "NOTICE $nick :Käyttäjän $3 oikeudet poistettu."; return 
       } else { putserv "NOTICE $nick :VIRHE! Käyttäjän oikeuksia ei voitu poistaa."; return }
      }
     }
    } else {
     if {![validuser $3]} {
      putserv "NOTICE $nick :Käyttäjää $2 ei ole."; return 
     } else {
      set k_o "[lindex [split [chattr [nick2hand $3] $chan] |] 1]"
      chattr $3 |-$k_o $chan
      if {[lindex [split [chattr [nick2hand $3] $chan] |] 1] == "-"} {
       putserv "NOTICE $nick :Käyttäjän $3 oikeudet poistettu."; return
      } else { putserv "NOTICE $nick :VIRHE! Käyttäjän oikeuksia ei voitu poistaa."; return }
     }
    }
   }
   if {$2=="banni"||$2=="ban"} {
    if {[isban $3 $chan]} {
     if {[killchanban $chan $3]} {
      putserv "NOTICE $nick :Banni poistettu."; return
     } else { putnotc $nick "epäonnistui.."; return 0 }
    } else { putnotc $nick "bannia ei ole"; return 0 }
   }
  }
 }
 if {$1 == "info"} {
  if {[matchattr $hand m|m $chan]} {
   global uptime version botnick
   set up "[string range [expr [expr [unixtime] - $uptime] / 60 / 60 / 24.0] 0 3]"
   set us "[countusers]"
   set ve "[lindex $version 0]"
   set ka "[llength [channels]]"
   set bn 0; foreach i [channels] {
    incr bn [llength [banlist $i]] 
   }
   putserv "PRIVMSG $chan ::: $botnick v.$ve :: käyttäjiä $us, kanavia $ka, banneja $bn :: päällä $up päivää ::"
  }
 }
 if {[string match "flood-*" $1]} {
  if {[matchattr $hand o|m $chan]} {
   set type [lindex [split $1 -] 1]
   if {$type == "pub"} {       
    if {[string is digit $2] && [string is digit $3] && $3 != ""} {
     channel set $chan flood-chan $2:$3
     putserv "PRIVMSG $chan :Public flood asetus on nyt $2 riviä, $3 sekunnissa."
     return
    } else {
     if {$2 == "" && $3 == ""} {
      set rivit "[lindex [split [lindex [channel info $chan] 9] :] 0]"
      set sekun "[lindex [split [lindex [channel info $chan] 9] :] 1]"
      putserv "PRIVMSG $chan :Public flood asetus on $rivit riviä, $sekun sekunnissa."
      return
     } else {
      putserv "NOTICE $nick :Public Flood rajat oltava numeroita."; return
     }
    }
   } elseif {$type == "ctcp"} {
    if {[string is digit $2] && [string is digit $3] && $3 != ""} {
     channel set $chan flood-ctcp $2:$3
     putserv "PRIVMSG $chan :CTCP flood asetus on nyt $2 pyyntöä, $3 sekunnissa."
     return
    } else {
     if {$2 == "" && $3 == ""} {
      set rivit "[lindex [split [lindex [channel info $chan] 10] :] 0]"
      set sekun "[lindex [split [lindex [channel info $chan] 10] :] 1]"
      putserv "PRIVMSG $chan :CTCP flood asetus on $rivit pyyntöä, $sekun sekunnissa."
      return
     } else {
      putserv "NOTICE $nick :CTCP Flood rajat oltava numeroita."; return
     }
    }
   } elseif {$type == "join"} {
    if {[string is digit $2] && [string is digit $3] && $3 != ""} {
     channel set $chan flood-join $2:$3
     putserv "PRIVMSG $chan :JOIN flood asetus on nyt $2 joinia, $3 sekunnissa."
     return
    } else {
     if {$2 == "" && $3 == ""} {
      set rivit "[lindex [split [lindex [channel info $chan] 11] :] 0]"
      set sekun "[lindex [split [lindex [channel info $chan] 11] :] 1]"
      putserv "PRIVMSG $chan :Join flood asetus on $rivit joinia, $sekun sekunnissa."
      return
     } else {
      putserv "NOTICE $nick :Join Flood rajat oltava numeroita."; return  
     }
    }
   }
  }
 }
 if {$1 == "kannuinfo"} {
  if {![matchattr $hand o|o $chan]} { return }
  set users(t) 0
  set users(n) 0
  set users(m) 0
  set users(o) 0
  set users(v) 0
  foreach i [userlist] {
   if {[lindex [split [chattr $i $chan] |] 1] != "-"} {
    set i "[lindex [split [chattr $i $chan] |] 1]"
    incr users(t) 
    if {[string match "*n*" $i]} { incr users(n); continue }
    if {[string match "*m*" $i]} { incr users(m); continue }
    if {[string match "*o*" $i]} { incr users(o); continue }
    if {[string match "*v*" $i]} { incr users(v); continue }
   }
  }
  set flood(chan) "[lindex [channel info $chan] 9]"
  set flood(ctcp) "[lindex [channel info $chan] 10]"
  set flood(join) "[lindex [channel info $chan] 11]"
  set bans "[llength [banlist $chan]]"
  putserv "PRIVMSG $chan :¤ Käyttäjät :: $users(t) \[ $users(n)(+n) $users(m)(+m) $users(o)(+o) $users(v)(+v) \] ¤ Flood :: \[ pub($flood(chan)) ctcp($flood(ctcp)) join($flood(join)) \] ¤ Banneja :: $bans ¤"
 }
 if {$1 == "mban"&&([isop $nick $chan]||[matchattr $hand o|o $chan])} {
  # matchban
  foreach i [banlist $chan] {
   set ban "[join [lindex $i 0]]"
   set min [lindex $i 2]
   if {$min==0} {set min "perm"} else {set min [expr ($min - [unixtime])/60]m}
   if {[string match -nocase [join $2] $ban]} {
    lappend bans "$ban\($min)"
   }
  }
  if {[info exists bans]} {
   set kpl [llength $bans]
   if {$kpl>15} {
    putmsg $chan "tuloksia ($kpl) yli 15 kpl, tarkenna hakua"; return 0
   }
   putmsg $chan "($kpl) \[ [join $bans] ]"
   return
  } else { putserv "PRIVMSG $chan :Ei tuloksia ($2)"; return }
 }
 if {$1 == "tunnista"} {
  set stat "[lindex [split [lindex [channel info $chan] [lsearch [channel info $chan] *xo_tunnistus*]]] 1]"
  if {$stat} {
   if {[isvoice $nick $chan] || [isop $nick $chan]} {
    if {[isvoice $nick $chan] && $stat != "2"} {
     return
    } else {
     if {[isop $nick $chan]} {
      set q "fov"
     } elseif {[isvoice $nick $chan] && ![isop $nick $chan]} {
      set q "v"
     } else { return }
     if {$hand != "*"} {
      chattr $hand |$q $chan
      if {[matchattr $hand |$q $chan]} {
       putserv "NOTICE $nick :Sinut on lisätty."
       return
      } else { putserv "NOTICE $nick :VIRHE! En saanut lisättyä sinua."; return }
     } else {
      if {[validuser $nick]} {
       setuser $nick hosts [maskhost [getchanhost $nick]]
       if {[matchattr [nick2hand $nick] |$q $chan]} {
        putserv "NOTICE $nick :En tunnistanut sinua tuosta hostista, lisäsin hostin, mutta sinulla on jo '$q' oikeus."
        return
       } else {
        chattr [nick2hand $nick] |$q $chan
       }
       if {[matchattr [nick2hand $nick] |$q $chan]} {
        putserv "NOTICE $nick :En tunnistanut sinua hostista, lisäsin hostin, lisäsin '$q' oikeudet."
        return
       }  
      } else {
       if {[adduser $nick [maskhost [getchanhost $nick]]]} {
        chattr [nick2hand $nick] |$q $chan
        if {[matchattr [nick2hand $nick] |$q $chan]} {
         putserv "NOTICE $nick :Sinut on lisättu '$q' oikeuksilla."
         return
        } else { putserv "NOTICE $nick :VIRHE! En voinut lisätä sinua."; return }
       } else { putserv "NOTICE $nick :VIRHE! En voinut lisätä sinua."; return }  
      }
     }
    }
   } else { putnotc $nick "sinulla ei ole tasoa kanavalla"; return 0 }
  }
 }
 set 1 "[string tolower [lindex [split $text] 1]]"
 set 2 "[string tolower [lindex [split $text] 2]]"
 if {$1 == "cycle"} {
  if {[matchattr $hand o|o $chan]||[isop $nick $chan]} {
   putserv "PART $chan :[lrange [split $text] 2 0]"
  }
 }
 if {$1 == "liity"} {
  if {[matchattr $hand n]} {
   if {![validchan $2]} {
    channel add $2
   }
  }
 }
 if {$1 == "poistu"} {
  if {[matchattr $hand m|n $chan]} {
   if {$2 != ""} {
    channel remove $2
   } else { channel remove $chan }
  }
 }
 if {$1=="hop"} {
  if {[matchattr $hand o|m $chan]} {
   putserv "PART $chan :hop requested by $nick ($hand)"
   putserv "JOIN $chan"
  }
 }
}

