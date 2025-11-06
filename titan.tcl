set titan(url) {http://www.l2extreme.com/forum/quick.php}
package require http

bind pub - !titan titan:pub
proc titan:pub {nick host hand chan text} {
 global titan
 set string 0
 set token [http::config -useragent Mozilla]
 set token [http::geturl $titan(url) -timeout 7000]
 upvar #0 $token state
 if {$state(status)=="timeout"} {
  putmsg $chan "Sivusto ei vastaa (7s), yritä uudelleen myöhemmin."
  return 0
 }
 set next 0
 foreach i [split $state(body) \n] {
  if {[string match -nocase *titan* $i]} {putlog $i}
  if {$next} {
   set next 0
   regsub -all -- {\<(.*?)>} $i "" string
   set string [string map {" " ""} $string]
   putlog "\002SEO HÄNES"
   break
  } elseif {[string match -nocase "*titan*" $i]} {set next 1; continue}
 }
 if {$string==0} {
  putmsg $chan ":: \[Titan] server offline ::"
  return 0
 }
 putmsg $chan ":: \[Titan] online, players ($string) ::"
 return 1
}


