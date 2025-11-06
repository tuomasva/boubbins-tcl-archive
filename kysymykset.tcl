bind pubm - "#% *" kysymykset:pubm
proc kysymykset:pubm {nick host hand chan text} {
 if {[llength $text] < 3} { return 0 }
 if {[string match "*\\?" $text] || [onkysymys $text]} {
  set 1 [lindex [split $text] 0]
  foreach i [chanlist $chan] {
   if {[string match "$i?" $1]} { set text [lrange [split $text] 1 end] }
  }
  putlog "Kysymys @ $chan, $nick: $text"
  set tied [open kysymykset.txt a]
  puts $tied "$text"
  close $tied
  return 1
 }
 return 0
}
proc onkysymys {text} {
 set 1 [lindex [split $text] 0]
 set alku "kuka miksi oletko haluatko haluutko ootko mix oox paljonko paljo onx onko vieläkö vielkö haluatko haluutko haluux tarvitsetko tarviitko tarviix omistatko omitax miksei miksiei kukas kukapa heitätkö juotko tko nko"
 foreach i $alku {
  if {[string match "*$i*" $1]} { putlog "Tunnistettiin kysymykseksi, sanasta $1"; return 1 }
 }
 return 0
}
