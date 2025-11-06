 ###############################
#    Fight Club (fc.tcl) v1.2   #
#   boubbin #tcl.fi @ QuakeNet  #
 ###############################


###
# Info
###
#
# Hakee Fight Club elokuvan quoteja hakuehdoilla. 
# Käytösssä koko Fight Club elokuvan käsikirjoitus (1328 quotea)
# eli ei perustu www-sivustoon.
# (erittäin kattava käsikirjoitus) (final screenplay)
# (source: http://www.geocities.com/weekend_game/final_scr1.htm)
#
#
#
#
#
#   Hakuehdot:
#
#   random  	 Random quoten
#   <numero>	 <numeroa> vastaava quote
#   <*match*>	 <*match*> lausetta vastaava quote
#
#  
#   Esimerkkejä
#
#   !fc          	"(Jack) You met me at a very strange time in my life" < 1328
#   !fc 4	 	"(Jack (v.o.)) With a gun barrel between your teeth, you speak only in vowels." < 4
#   !fc *bitch tits*	Haku löysi seuraavat quotet < 12 16
#   !fc *men is*	"(Jack) Yes, we're men. Men is what we are." < 15
#
#
#
#
#
########



###
# Asetukset
###
#
#
# (!! MUISTA MUUTTAA TÄMÄ ASETUS !!)
# Aseta kanava(t) joilla scripta on käytössä (erotettuna väleillä)
set fc(kanava) "#carrols #mgs.fi #tcl.fi #medulla_oblongata #suomi #sme05l"
#
#
# (!! MUISTA MUUTTAA TÄMÄ ASETUS !!)
# Aseta tiuedoston sijainti josta quotet haetaan
set fc(tiedosto) "db/fc.txt"
#
#
# Aseta komento jolla scripta aktivoituu
set fc(trigger) "!fc"
#
#
# Aseta flagit joilla scripta aktivoituu
set fc(flagit) "-|-"
#
#
# Mikäli tämän asetuksen arvo on 1 scripta toimii vain henkilöllä
# jotka ovat opattanua (@) kanavalla.
set fc(tarviixop) "0"
#
#
# Voiko montaa quotea hakea samaan aikaan?
# esim. !fc 44,45,46,47
# 1 = kyllä
# 2 = ei
set fc(valitse) "1"
#
# Mikäli ylempi asetus on 1, aseta tähän erotin joka tulee olla
# haluttujen quotenumeroiden välissä
# vakiona !fc 44 45 46 47
set fc(erotin) " "
#
#
########



###
# Script (do not touch plz)
###

bind pub $::fc(flagit) $::fc(trigger) pub:fc
proc pub:fc {nick host hand chan text} {
 global fc 
 if {[lsearch $fc(kanava) [string tolower $chan]] == "-1"} { return 0 }
 set fc(nextline) 0
 set nimi ""
 set quote ""
 set found 0
 if {$text == ""} {
  set rand [rand 1329]
 } elseif {[string is digit $text]} {
  if {$text > 1328} { putmsg $chan "Liia iso. Quoteja 1328"; return 0 }
  set rand $text
 } elseif {[regexp -nocase {[0-9]{1,}} [string map {" " ""} $text]]} {
  set rand [lindex [split $text $fc(erotin)] 0]
 } else {
  set quotenums ""
  set rand "-1"
  set pattern $text
 }
 set file [open $fc(tiedosto) r]
 set x 0; set z 0
 while {![eof $file]} {
  set line [gets $file]
  if {$line == ""} {
   if {$fc(nextline) == 1} {
    if {$rand == "-1"} {
     if {[string match -nocase $pattern "$nimi $quote"]} {
      lappend quotenums $x
      set ainoonimi "$nimi"
      set ainooquote "$quote"
      set ainoonum $x
      set fc(nextline) 0
      set nimi ""
      set quote ""
      continue
     } else { set fc(nextline) 0; set nimi ""; set quote ""; continue }
    } elseif {$rand == "$x"} {
     set found 1; break
    } else { 
     set nimi ""; set quote ""; set fc(nextline) 0; continue
    }
   } else {
    continue
   }
  }
  set line1 [string map {\" \\"} $line] 
  set 1 [lindex [split $line1] 0]
  if {$fc(nextline) == 1} {
   lappend quote $line
   set found 1
  }
  if {[string match *:* $line]} {continue}
  if {$1 == "INT." || $1 == "PG" || $1 == "EXT."} {continue}
  if {[string is upper [string map {" " ""} $line]] || $line == "JACK (V.O.)"} {
   incr x
   set nimi "[ekaisol $line]"
   set fc(nextline) 1
  }
 }
 if {$rand == "-1"} {
  if {[llength $quotenums] == 1} {
   putmsg $chan "\"($ainoonimi) [join $ainooquote]\" < $ainoonum" 
  } elseif {[llength $quotenums] >= 2} { 
   putmsg $chan "Haku löysi seuraavat quotet < $quotenums"
  } else { putmsg $chan "Haku ei löytänyt yhtään quotea, tarkenna hakuasi." }
 } elseif {$found} { 
  putmsg $chan "\"($nimi) [join $quote]\" < $x"
  close $file
  if {[llength $text]>1} {
   foreach i [lrange [split $text] 1 end] {
    if {![string is digit $i]} {continue} 
    pub:fc $nick $host $hand $chan $i
   }
  }
  set found 0
  return 1
 } else { putmsg $chan "Eioo." }
 set fc(nextline) 0
 close $file
 return 1
}
proc ekaisol {text} {
 if {[llength $text] > 1} {
  foreach i $text {
   lappend ntext "[string toupper [string index $i 0]][strlwr [string trimleft $i [string index $i 0]]]"
  }
 } else {
  set ntext "[string toupper [string index $text 0]][strlwr [string trimleft $text [string index $text 0]]]"
 }
 return "$ntext"
}
putlog "FightClub v1.2 Ladattu :: BouBBIN \002#tcl.fi\002 @ QuakeNet"
putlog "`--> $::fc(trigger) @ $::fc(kanava)"
