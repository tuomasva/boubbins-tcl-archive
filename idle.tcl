bind pub - !idle short:idle
proc short:idle {nick host hand chan text} {
 if {[botisop $chan]} {
  if {[isop $nick $chan]||[iso $nick $chan]} {
   set top_n_plus_1_not_sorted {}
   foreach i [chanlist $chan] {
    if {[string length $i]=="1"||$i=="$nick"||[matchattr $i b]} {continue}
    lappend top_n_plus_1_not_sorted "[getchanidle $i $chan] $i"
   }
   set top10 {}
   set top10raw [lrange [lsort -increasing -integer -index 0 "$top_n_plus_1_not_sorted"] 0 9]
   set highidle [lindex [lindex $top10raw end] 0]
   foreach i $top10raw {
    lappend top10 [lindex $i end]([lindex $i 0]min)
   }
   putmsg $chan ": top10 aktiivisuus@$highidle\min : [join $top10]"
   return 1
  }
 }
}
