bind pub f|f !palkka palkka:pub
proc palkka:pub {nick host hand chan text} {
 if {$chan != "#carrols"} { return 0 }
 if {[llength $text] > 0} {
  if {[getuser $hand XTRA palkkatiedot] != ""} {
   set veroprosentti [lindex [split [getuser $hand XTRA palkkatiedot]] 0]
   set tuntipalkka [lindex [split [getuser $hand XTRA palkkatiedot]] 1]
   set tyotunnit [lindex [split $text] 0]
   set netto [expr $tuntipalkka * $tyotunnit]
   set brutto [expr $netto * 0.[string map {. ""} [expr 100 - $veroprosentti]]]
   putmsg $chan "$nick :: Netto $brutto\e @ $tyotunnit :: Brutto $netto\e :: ( Vero(%) $veroprosentti :: Tuntipalkka $tuntipalkka )"
  }
 }
}
