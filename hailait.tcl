set hailait(kanavat) {#espoo #suomi #mgs.fi #sme05l #carrols #sanapeli #dev-tcl}
set hailait(raja) {8}
set hailait(rajap) {35}
set hailait(need) 0

bind pubm - "#* *" hailait:pubm

proc hailait:pubm {nick host hand chan text} {
 global hailait
 if {[lsearch -exact $hailait(kanavat) [strlwr $chan]]<0} {return 0}
 if {[isop $nick $chan]||[iso $nick $chan]||[matchattr $hand f|f $chan]} {return 0}
 if {[llength [split $text]]<$hailait(raja)&&[expr ([llength $text]/$hailait(raja))*100]<$hailait(rajap)} {return 0}
 hailait:need 0
 set found 0
 set nicklist [chanlist $chan]
 foreach i [split $text] {
  set 1 [string map {@ "" + "" % ""} [strlwr $i]]
  if {[string length [split $1]]==1} {continue}
  if {[lsearch -exact $nicklist $1]>=0} {
   incr found
   if {$found>=$hailait(raja)||[expr ($found.0/$hailait(raja))*100]>=$hailait(rajap)} {
    hailait:need 1
    break
   } {continue}
  }
 }
 if {[hailait:need]} {
  set reason {Massiivinen highlight, mees pois niin kaikilla on hauskempaa (30days ban)}
  newchanban $chan [maskhost [getchanhost $nick]] $::botnick $reason) 43200
  hailait:need 0
 } else {return 0}
}
proc hailait:need {{p ""}} {
 global hailait
 if {$p==""} {return $hailait(need)}
 if {$p} {set hailait(need) 1} {set hailait(need) 0}
}
