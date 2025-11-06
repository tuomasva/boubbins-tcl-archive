bind pub -|- !laske laske:core
proc laske:core {nick host hand chan text} {
 set lasku [string map {+ "" - "" * "" / "" ( "" ) "" pow "" sin "" cos "" tan "" , "" . "" ^ ""} $text]
 if {[string match -nocase *roti $text]} {
  set kerroin "[lindex [split $text *] 0]"
  putmsg $chan "$text = $kerroin"
  return 0
 }
 if {[string match -nocase *baarireissu $text]} {
  set kerroin "[lindex [split $text *] 0]"
  set raha 15
  set random "[rand 100]"
  set kulutus [expr $kerroin*($raha+$random)]
  putmsg $chan "$text = $kulutus\e"
  return 0
 }
 if {[string is digit $lasku]} {
  #set tulos [string map {, .} $text]
  set tulos $text
  catch {[expr $text]} tulos1
  if {[string match -nocase "syntax error in expression*" $tulos1]} {putmsg $chan "virheellinen laskutoimitus, syntaksi @ http://tcl.activestate.com/man/tcl8.3/TclCmd/expr.htm"; return 0}
  set tulos [expr $tulos]
  putmsg $chan "$text :: [join $tulos]"
  return 1
 }
}
