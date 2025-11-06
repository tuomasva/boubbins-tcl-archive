set jopet(vastataan) {{kahvit {irish coffeet}} {kahvii {irish coffee}} {kahvin {irish coffeen}} {kahvi {irish coffee}} {kahvia {irish coffeeta}} {kahvetta {irish coffeeta}} {coffeeta {irish coffeeta}} {liigassa linnassa} {ostin varastin} {nätti läski} {yliopisto amis} {yliopistoon amikseen} {yliopistolla amiksessa} {illalla aamulla} {poika ottopoika}}
set jopet(kanavat) "#do2 #sme05l #dev-tcl"
set jopet(kutsu) 0
bind pubm - "#*" jopet:main

proc jopet:main {nick host hand chan text} {
 global jopet
 set khan [strlwr $chan]
 if {[lsearch -exact $jopet(kanavat) $khan]<0} {return 0}
 if {$jopet(kutsu)>6} {return 0}
 if {![info exists jopet(init)]} {set jopet(init) 1; jopet:init}
 if {$jopet(kutsu)==6} {timer 2 jopet:nollaa; incr jopet(kutsu); return 0}
 foreach i $text {
  if {[lsearch $jopet(sanat) $i]>=0} {
   set vastaus $jopet(_[strlwr $i])
   putmsg $chan "($vastaus)"
   incr jopet(kutsu)
   return 1
  }
 }
 return 0
}
proc jopet:nollaa {} {
 global jopet
 set jopet(kutsu) 0
 return 1
}
proc jopet:init {} {
 global jopet
 set x -1
 set jopet(sanat) {}
 foreach i $jopet(vastataan) {
  incr x
  set sana [lindex $i 0]
  lappend jopet(sanat) $sana
  set jopet(_$sana) [lindex $i end]
 }
 return 1
}



