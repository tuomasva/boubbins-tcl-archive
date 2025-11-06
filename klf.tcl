
set klf(waiting) {<font face="Verdana" size="1"><span style="letter-spacing: 4pt">&nbsp;}

package require http

bind pub - !klf klf:pub
proc klf:pub {nick host hand chan text} {
 if {[getplaying]==0} {
  putmsg $chan ":: <none> :: muuta ohjelmaa ::"
  return 0
 } else {
  putmsg $chan ":: KLF : [getplaying] ::"
 }
}
proc getplaying {} {
 set g {}
 set token [http::config -useragent Mozilla]
 set token [http::geturl http://www.klf.fi -timeout 3000]
 upvar #0 $token state
 if {$state(status)=="timeout"} {
  putlog "klf.tcl : sivusto ei vastaa.. (3s)"
  putmsg $chan "Sivusto ei vastaa (3s), yritä uudelleen."
  return 0
 }
 set f 0
 foreach i [split $state(body) \n] {
  if {$i==""} {continue}
  if {[string match -nocase $::klf(waiting) $i]} {set f 1; continue}
  if {$f} {
   set g $i
   break
  }
 }
 if {$g==""} {set g 0}
 return $g
}
