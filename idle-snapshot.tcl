 ###############################
#      Idle versio 0.135        #
# BouBBIN #tcl.fi @ Quakenet    #
################################

##
# Botti kertoo kanavalla haettavan
# henkilön idlaus ajan sekä serverillä
# olo ajan. Tiedot perustuvat serverin
# lähettämään tietoon, ja VOIVAT sisältää
# virheellisiä/epätarkkoja tietoja.
#
# Scripta toimii automaattisesti kaikilla
# kanavilla. Mikäli sinulla on tarve estää
# sen käyttö jollakin tietyllä kanavalla
# aseta kanavalle "+ei-idle" kanava asetus
# (.chanset #kannu +ei-idle)
##


###################
# < C0nf 0r di3 > #
###################

# Scripta on ajateltu toimivan kahdella(2) komento merkillä
# esim. 'Botti' 'idlaus' <henkilö>
# Mikäli käytät perus arvoja -> !hae idle <henkilö>
# Aseta tähä ensimmäinen komento merkki, yleensä botin nimi.
# (poistettu $botnick muuttujan käyttö erilaisista virheistä johtuen)
set idle_f "Botti"

# Aseta tähän toinen komento merkki jolla scripta aktivoituu.
set idle_s "idlaus"

# Aseta tämä asetus 1 :ksi mikäli haluat VAIN oppien (@) pystyvän
# hakemaan idle tietoja.
# ([1] vain op <> [0] kaikki)
set idle_esto "0"

# Ei tarvii conffii näitä enään.

setudef flag ei-idle
bind pubm - "#% *" testi
bind raw - 317 raw
bind raw - 402 notf
bind raw - 313 irco

proc raw {from keyword text} {
 global idle_chan x
 if {$idle_chan == ""} { return }
 regsub -all {:seconds|idle,|signon|time} $text "" i
 set aah [lindex [split $i] 3]
 set idle_serv [duration [expr [clock seconds] - $aah]]
 set idle_temp [lindex [split $i] 2]
 set idle_nick [lindex [split $i] 1] 
 set idle_dura [duration $idle_temp]
  regsub -all -- {years} $idle_dura "vuotta" idle_dura
  regsub -all -- {year} $idle_dura "vuoden" idle_dura
  regsub -all -- {weeks} $idle_dura "viikkoa" idle_dura
  regsub -all -- {week} $idle_dura "viikon" idle_dura
  regsub -all -- {days} $idle_dura "päivää" idle_dura
  regsub -all -- {day} $idle_dura "päivän" idle_dura
  regsub -all -- {hours} $idle_dura "tuntia" idle_dura
  regsub -all -- {hour} $idle_dura "tunnin" idle_dura
  regsub -all -- {minutes} $idle_dura "minuuttia" idle_dura
  regsub -all -- {minute} $idle_dura "minuutin" idle_dura
  regsub -all -- {seconds} $idle_dura "sekunttia" idle_dura
  regsub -all -- {second} $idle_dura "sekunnin" idle_dura
  regsub -all -- {years} $idle_serv "vuotta" idle_serv
  regsub -all -- {year} $idle_serv "vuoden" idle_serv
  regsub -all -- {weeks} $idle_serv "viikkoa" idle_serv
  regsub -all -- {week} $idle_serv "viikon" idle_serv
  regsub -all -- {days} $idle_serv "päivää" idle_serv
  regsub -all -- {day} $idle_serv "päivän" idle_serv
  regsub -all -- {hours} $idle_serv "tuntia" idl_eserv
  regsub -all -- {hour} $idle_serv "tunnin" idle_serv
  regsub -all -- {minutes} $idle_serv "minuuttia" idle_serv
  regsub -all -- {minute} $idle_serv "minuutin" idle_serv
  regsub -all -- {seconds} $idle_serv "sekunttia" idle_serv
  regsub -all -- {second} $idle_serv "sekunnin" idle_serv
 putserv "PRIVMSG $idle_chan :Henkilö ($idle_nick) on idlannut ($idle_dura) Henkilö on ollut ircissä ($idle_serv)"
 unset idle_chan; unset idle_nick; unset x
}
proc testi {nick uhost hand chan text} {
 global idle_chan x idle_f idle_s idle_esto
 if {[lsearch "[channel info $chan]" "+ei-idle"] != "-1"} { return }
 set 1 [lindex [split $text] 0]
 set 2 [lindex [split $text] 1]
 if {$1 != "$idle_f" || $2 != "$idle_s"} { return }
 if {$idle_esto == "1"} {
  if {![isop $nick $chan]} { return }
 }
 set x "[lindex [split $text] 2]" 
 set idle_chan "$chan"
 if {[lindex [split $text] 1] == "$idle_s"} {
  set x "[lindex [split $text] 2]" 
  putserv "WHOIS $x"
  putserv "WHOIS $x $x"
  putlog "$nick ($uhost) tarkastelee henkilön ($x) idleä kanavalla ($chan)"
 } else { return }
}
proc notf {from keyword text} {
 global idle_chan x
 if {$idle_chan != ""} {
 putserv "PRIVMSG $idle_chan :Henkilöä ($x) ei löydy"
 }
}
proc irco {from keyword text} {
 global idle_chan x
 putserv "PRIVMSG $idle_chan :Henkilö ($x) on IRCop joten tietoja ei saatu"
}
putlog "Idle 0.135 Ladattu! BouBBIN #tcl.fi @ Quakenet"
putlog "-> Käyttö: $idle_f $idle_s <nimi>" 
