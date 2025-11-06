package require http

set aurinko(kannut) "#dev-tcl #do2 #sme05l"
#set aurinko(kannut) "#carrols #suomi #sb32 #intti #tcl.fi #eggdrop.fi"

bind time - "03 00 *" aurinko:proc
proc aurinko:proc {min hour day month year} {
 global aurinko
 set aurinko(sivu) "http://www.illord.iki.fi/illord/"
 set aurinko(agent) "Mozilla"
 set aurinko(token) [http::config -useragent $aurinko(agent)]
 set aurinko(token) [http::geturl $aurinko(sivu)]
 upvar #0 $aurinko(token) state
 set param 0
 foreach i [split $state(body) \n]  {
  if {!$param} { 
   if {[string match -nocase "*<i>" $i]} { set param "1"; continue } 
  } else {
   if {[string match -nocase "</i>*" $i]} { break }
   if {[llength $i] < 2} { continue }
   regsub -all -nocase -- {\<(.*?)>} $i " " k
   if {[string match -nocase "*aurinko nousee*" $k]} {
    set aurinko(1) "[string map {Helsingiss‰ "" t‰n‰‰n ""} $k]"
   }
  }
 }
 if {[info exists aurinko(1)]} {
  set pvm "T‰n‰‰n on [clock format [unixtime] -format "%d.%m.%Y"]"
  lappend pvm [join $aurinko(1)]
  set aurinko(pvm) "[join $pvm]"
 } else { putlog "Virhe! Tietoja ei saatu www-sivulta"; return 0 }
}
