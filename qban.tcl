 ###############################
# Authname ban versio 2.127 beta #
#   BouBBIN #tcl.fi @ Quakenet   #
 ################################

##
# Henkilön bannaus hänen Authnimen perusteella mahdollistaa
# luopumisen hankalista "dynaamisista" hosteista.
# Miinus puoli on se että se ei toimi jos henkilö EI ole
# authannut Q:lle, ja toimii vain Quakenetissä, tai serverillä
# joka antaa RAW 330 replynä authnimen (esim. irc.notanet.org)
#
# Kanavalla pitää olla +qbanni kanava asetus päällä, mikäli haluat
# botin bannivan lisätyt authnimet, lisää se näin:
# .chanset #kanava +qbanni
#
# HUOM 1!
# AUTHNIMET LUETTELOSSA OVAT KANAVA KOHTAISET, ELI MIKÄLI HALUAT
# AUTHNIMEN "jack" BANNITTAVAKSI KANAVALLA #kanava1 ja #kanava2
# SE PITÄÄ LISÄTÄ MOLEMMILLA KANAVILLA.
#
# HUOM 2!
# AUTHNIMEN SAAMISEKSI BOTTI JOUTUU TEKEMÄÄN /whois KOMENNON HENKILÖLLE
# TÄMÄ TARKOITTAA MYÖS SITÄ ETTÄ BOTTI SAATTAA FLOODATA ITSENSÄ ULOS
# JOKA ON KYLLÄ EPÄTODENNÄKÖISTÄ MUTTA VOI TAPAHTUA.
##

##
# Komentoja:
#
# Botti authban lisää <authnimi> - lisää uuden authnimen kanavan banni luotteloon.
# Botti authban poista <authnimi> - poistaa bannin banniluettelosta
# Botti authbannit - kertoo kanavalle lisätyt authbannit
##

##
# C0nf:
#
# Aseta tähän komento merkki joka on ensimmäinen sana komennossa
# esim. Botti lisää authban Jack
set qban_f "Botti"
#
# Aseta tähä syy jolla henkilö kickataan kanavalta
set qban_syy "You are BANNED from this channel."
##


# Älä koska näihin.
setudef flag qbanni
bind raw - 330 qbanni_raw
bind join - * qbanni_join
bind pubm - "#% $qban_f *" qbanni
proc qbanni {nick host hand chan text} {
 set 1 "[string tolower [lindex [split $text] 1]]"
 set 2 "[string tolower [lindex [split $text] 2]]"
 set 3 "[string tolower [lindex [split $text] 3]]"
 set 4 "[string tolower [lindex [split $text] 4]]"
 regsub -all {ä} "$2" "a" 2a
 if {$1 == "authban"} {
  if {$2a == "lisaa"} {
   if {[matchattr $hand m|m $chan]} {
    if {[file exists $chan.authbannit.txt]} {
     set file [open $chan.authbannit.txt r+]
     while {![eof $file]} {
      if {$3 == "[gets $file]"} { 
       putserv "PRIVMSG $chan :Authban on '$2' jo lisätty"; return 
      }
     }
     puts $file "$3"
     close $file
     putserv "NOTICE $nick Tehty."
     return
    } else { 
     set file [open $chan.authbannit.txt w]
     puts $file "$3"
     close $file
     putserv "NOTICE $nick Tehty."
     return
    }
   } else { putserv "NOTICE $nick :Et ole master"; return }
  }
  if {$2a == "poista"} {
   if {[matchattr $hand m|m $chan]} {
    if {![file exists $chan.authbannit.txt]} {
     putserv "PRIVMSG $chan :Kanavalle ei ole authbanneja."
     return
    } else {
     set file "[open $chan.authbannit.txt r]"
     set fil3 "[open $chan.authbann1t.txt a+]"
     set poistettu ""
     while {![eof $file]} {
      set tmp "[gets $file]"
      if {$3 != "$tmp"} {
       puts $fil3 "$tmp" 
      } else { set poistettu "1" }
     }
     close $file; close $fil3
     exec rm $chan.authbannit.txt 
     exec mv $chan.authbann1t.txt $chan.authbannit.txt
     if {$poistettu == "1"} { 
      putserv "PRIVMSG $chan :Authbanni '$3' poistettu."; return
     } else { putserv "PRIVMSG $chan :Authbannia '$3' ei ole lisätty."; return } 
    }
   }
  }
 }
 if {$1 == "authbannit"} {
  if {![matchattr $hand m|m $chan]} { return }
  if {![file exists $chan.authbannit.txt]} {
   putserv "PRIVMSG $chan :Kanavalle ei ole lisännyt authbanneja."; return 
  } else {
   set file "[open $chan.authbannit.txt r]"
   while {![eof $file]} {
    append bans "[gets $file] "
   }
   close $file
   putserv "PRIVMSG $chan :Authbannit: $bans"
   return
  }
 }
}
proc qbanni_join {nick host hand chan} {
 if {[lsearch [channel info $chan] "+qbanni"] == "-1"} { return }
 if {[file exists $chan.authbannit.txt]} {
  global qbanni_nick qbanni_chan
  set qbanni_nick "$nick"; set qbanni_chan "$chan"
  putserv "WHOIS $nick"
 }
}
proc qbanni_raw {server numeric text} {
 global qbanni_nick qbanni_chan
 if {[lindex [split $text] 3] == "authed"} {
  set tmp "[lindex [split $text] end]" 
 } else {
  set tmp "[lindex [split $text] 2]" 
 }
 set tmp [string tolower $tmp]
 if {$qbanni_nick != "" && $qbanni_chan != ""} {
  set file "[open $qbanni_chan.authbannit.txt]"
  while {![eof $file]} {
   if {$tmp == "[string tolower [gets $file]]"} {
    putquick "MODE $qbanni_chan -ov+b $qbanni_nick $qbanni_nick *!*[getchanhost $qbanni_nick]"
    putquick "KICK $qbanni_chan $qbanni_nick :$qban_syy"
    return
   }
  }
 } else { putserv "PRIVMSG #carrols :globalonti ei onnaa" }
}
putlog "Authname ban versio 2.127 Ladattu! BouBBIN #tcl.fi @ Quakenet"
