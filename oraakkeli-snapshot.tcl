package require http
set agent "Mozilla"
set address "http://www.lintukoto.net/viihde/oraakkeli/index.php?" 


bind pub - !oraakkeli pub:oraakkeli

proc pub:oraakkeli { nick host handle chan args } {
  if {[string tolower $chan] != "#carrols"} { return 0 }
  global agent address
set address "http://www.lintukoto.net/viihde/oraakkeli/index.php?"
  set kysymys ""

  if {[llength $args] < 1} {
    puthelp "NOTICE $nick :Käyttö: !oraakkeli kysymys"
    return 1
  }
  
  for { set index 0 } { $index < [llength $args] } { incr index } {
    set kysymys "$kysymys[lindex $args $index]"
    if {$index < [llength $args] - 1} then {
      set query "$kysymys+"
    }
  }
  
  set formated [http::formatQuery "kysymys" $kysymys]
  set addr ""
  append addr $address
  append addr $formated
  append addr "&html=0"
  set token [http::config -useragent $agent]
  set token [http::geturl $addr]
  upvar #0 $token state
  set max 0

  putlog "Oraakkeli: $addr"
  set vastaus [string trim $state(body)]
  putserv "PRIVMSG $chan :$nick: $vastaus"
}
