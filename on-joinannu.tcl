 ############################
#   On joinannut versio 4.2  #
# BouBBIN #tcl.fi @ Quakenet #
 ############################

##
# Kertoo kuinka kauan henkilö on ollut kanavalla. Mikäli botti
# on joinannut kanavalla vasta henkilön jälkeen se palauttaa
# oman uptimensä ja kertoo henkilön olleen kanavalla ainakin uptimensä
# verran.
#
# Mikäli haluat estää scriptan käytön tietyllä kanavalla lisää kanavalle +ei-join
# kanava asetus, lisäät sen DCC/CTCP chatin eli Partylinen kautta näin:
# .chanset #kanava +ei-join
# Muussa tapauksessa scripta toimii joka kanavalla.
##

##
# Conf
# Aseta tähän ensimmäinen komento merkki jolla scripta toimii esim:
# BOTTI joini <henkilö>
set oj_f "Finlandia"
#
# Aseta tähän toinen komento merkki jolla scripta toimii esim:
# Botti JOINI <henkilö>
set oj_s "joini"
#
##

# Älä koske näihin.
setudef flag ei-join
bind pubm - "#% *" oj_headi
proc oj_headi {nick host hand chan text} {
 if {[lsearch [channel info $chan] "-ei-join"] == "-1"} { return }
 global oj_f oj_s uptime
 set 1 "[string tolower [lindex [split $text] 0]]"
 if {$1 != "[string tolower $oj_f]"} { return }
 set 2 "[string tolower [lindex [split $text] 1]]"
 if {$2 != "[string tolower $oj_s]"} { return }
 set 3 "[string tolower [lindex [split $text] 2]]"
 if {![onchan $3 $chan]} { return }
 if {[getchanjoin $3 $chan] == "0"} {
  set tmp "[duration [expr [unixtime] - $uptime]]"
  regsub -all -- {years} $tmp "vuotta" tmp
  regsub -all -- {year} $tmp "vuoden" tmp
  regsub -all -- {weeks} $tmp "viikkoa" tmp
  regsub -all -- {week} $tmp "viikon" tmp
  regsub -all -- {days} $tmp "päivää" tmp
  regsub -all -- {day} $tmp "päivän" tmp
  regsub -all -- {hours} $tmp "tuntia" tmp
  regsub -all -- {hour} $tmp "tunnin" tmp
  regsub -all -- {minutes} $tmp "minuuttia" tmp
  regsub -all -- {minute} $tmp "minuutin" tmp
  regsub -all -- {seconds} $tmp "sekunttia" tmp
  regsub -all -- {second} $tmp "sekunnin" tmp
  putserv "PRIVMSG $chan :En ole nähnyt henkilön '$3' joinivan, mutta hän on ollut kanavalla $chan ainakin $tmp"
  return
 } else {
  set tmp "[duration [expr [unixtime] - [getchanjoin $3 $chan]]]"
  regsub -all -- {years} $tmp "vuotta" tmp
  regsub -all -- {year} $tmp "vuosi" tmp
  regsub -all -- {weeks} $tmp "viikkoa" tmp
  regsub -all -- {week} $tmp "viikkon" tmp
  regsub -all -- {days} $tmp "päivää" tmp
  regsub -all -- {day} $tmp "päivän" tmp
  regsub -all -- {hours} $tmp "tuntia" tmp
  regsub -all -- {hour} $tmp "tunnin" tmp
  regsub -all -- {minutes} $tmp "minuuttia" tmp
  regsub -all -- {minute} $tmp "minuutin" tmp
  regsub -all -- {seconds} $tmp "sekunttia" tmp
  regsub -all -- {second} $tmp "sekunnin" tmp
  putserv "PRIVMSG $chan :Henkilö '$3' joinasi $tmp sitten, kanavalle $chan"
  return
 }
}
putlog "On joinannu 4.2 ladattu! BouBBIN #tcl.fi @ Quakenet"
putlog "-> Käyttö: $oj_f $oj_s <henkilö>"
