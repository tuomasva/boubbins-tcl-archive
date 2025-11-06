package require http

set pages(url) {http://www.tiehallinto.fi/alk/tiesaa/tiesaa_maak_}
set pages(num) {1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19}
set pages(ext) {.html}

set pages(match) {<TD WIDTH=260><FONT FACE="Helvetica, Arial" SIZE=2>???*</FONT></TD>}

bind dcc n saa get:pages
proc get:pages {hand idx text} {
 global pages

 putlog "Variables are now globaled..."
 putlog "Formatting core settings, http, variables, browser, open files..."


 set token [http::config -useragent Mozilla]
 set file [open mittauskohteet.db w]

 putlog "format done. going to foreach all numbers.."

 foreach i $pages(num) {
  set g $pages(url)
  append g $i
  append g $pages(ext)

  putlog "now looking into -> $g"

  set token [http::geturl $g -timeout 8000]
  upvar #0 $token state
  if {$state(status)=="timeout"} {
   putlog "Sivusto ei vastaa (8s), yritä uudelleen."
   return 0
  }
  set kohteet {}
  foreach k [split $state(body) \n] {
   if {[string match -nocase $pages(match) $k]} {
    regsub -all -- {\<(.*?)>} $k "" string
    set string [string map {, ""} [lrange [split $string ;] 2 end]]
    lappend kohteet $string
   }
  }
  set tmp "$i\::[join $kohteet]"
  putlog "insertting.. $tmp"
  puts $file "$tmp"
 }
 putlog "unformatting core..."
 close $file
}
