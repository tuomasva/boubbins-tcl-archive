set tn(kanava) "#do2"
set tn(db) "db/tilinumerot.db"

bind pub - !tn tilinumerot
bind pub - !tili tilinumerot
bind pub - !tilinumero tilinumerot
bind pub - !tnumero tilinumerot
bind pub - !pankki tilinumerot
bind pub - !taxinumero tilinumerot
bind pub - !tilinumba tilinumerot

proc tilinumerot {nick host hand chan text} {
 global tn
 if {![string match -nocase $chan $tn(kanava)]} {return 0}
 if {$text==""} {
  putmsg $chan "http://boubbin.users.daug.net/WHERE_THE_FUCK_IS_MY_MONEY_EH/zurich.jpg"
  return 0
  if {$hand!=""&&$hand!="*"} {
   if {[gettn $hand]=="0"||[gettn $hand]==""} {putmsg $chan "$nick: et ole asettanut tilinumeroasi (!tili <numero> <pankki>)"; return 0}
   set tiedot [gettn $hand]
   set numero [lindex [split $tiedot] 0]
   set pankki [lindex [split $tiedot] 1]
   putmsg $chan "$nick: Tilinumerosi on \"$numero\" @ $pankki"
   return 1
  } else {
   putmsg $chan "$nick: en tunne sinua, joten sinulla ei voi ola tilinumeroa."
   return 0
  }
 } elseif {[llength $text]==1} {
  set tiedot [gettn $text]
  if {$tiedot==""||$tiedot==0} {putmsg $chan "$nick: annetulla handlella ei löytynyt tietoja."; return 0}
  set tnl [lindex [split $tiedot] 0]
  set pankki [lindex [split $tiedot] 1]
  putmsg $chan "$nick: henkilön ($text) tilinumero on \"$tnl\" @ $pankki"
  return 1
 } else {
  set numero [lindex [split $text] 0]
  set pankki [lindex [split $text] 1]
  if {![string match -nocase *?????-?????* $numero]} {putmsg $chan "$nick: kelvoton tilinumero, annettava muodossa <nn..>-<nn..>, esim 1234-4321"
   return 0
  }
  if {![string is digit [string map {- ""} $numero]]} {putmsg $chan "$nick: kelvoton tilinumero, annettava muodossa <nn..>-<nn..>, esim 1234-4321"
   return 0
  }
  savetn $hand $numero $pankki
  return 1
 }
}
proc gettn {hand} {
 global tn
 if {![file exists $tn(db)]} {return 0}
 set file [open $tn(db) r]
 set data [read -nonewline $file]
 close $file
 foreach i [split $data \n] {
  set nimi [lindex [split $i] 0]
  if {[string match -nocase $hand $nimi]} {return "[lrange [split $i] 1 end]"}
 }
 return ""
}
proc savetn {hand numero pankki} {
 global tn
 set nick [hand2nick $hand]
 set file [open $tn(db) r]
 set data [read -nonewline $file]
 close $file
 foreach i [split $data \n] {
  set nimi [lindex [split $i] 0]
  if {[string match -nocase $hand $nimi]} {
   set num [lindex [split $i] 1]
   set bank [lindex [split $i] end]
   if {$numero=="$num"&&$bank=="$pankki"} {putmsg $tn(kanava) "$nick: annetut tiedot ovat jo minulla, mitä haluat tehdä?"; return 0}
   tn:db:fix $hand $numero $pankki
   putmsg $tn(kanava) "$nick: uusittu tiedot, pankkina ($pankki), ja tilinumerona ($numero)"; return 1
  }
 }
 set file [open $tn(db) a]
 puts $file "$hand $numero $pankki"
 close $file
 putmsg $tn(kanava) "$nick: tiedot tallessa, pankkina ($pankki), tilinumerona ($numero)"; return 1
 return ""
}
proc tn:db:fix {hand num pankki} {
 global tn
 if {![file exists $tn(db)]} {return 0}
 set file1 [open $tn(db) r]
 set file2 [open tndb w]
 set data [read -nonewline $file1]
 set raw {}
 foreach i [split $data \n] {
  set nimi [lindex [split $i] 0]
  if {![string match -nocase $hand $nimi]} {
   puts $file2 $i
  }
 }
 puts $file2 "$hand $num $pankki"
 close $file2
 file delete $tn(db)
 file rename tndb $tn(db)
 return 1
}
