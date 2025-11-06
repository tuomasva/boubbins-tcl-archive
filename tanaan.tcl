
set tanaan(trigger) "!t‰n‰‰n"
set tanaan(url) "http://lintukoto.net/lintukoto/tanaan/"
set tanaan(kanavat) ""
set tanaan(kanavatei) "#klf100mhz #eggdrop.fi #matsi #help #help.script #eggdrop.support #tcl #script.fi"
set tanaan(tiedosto) "db/tanaan.txt"

package require http

bind pub - $::tanaan(trigger) tanaan:pub
bind pub - !tanaan tanaan:pub
bind time - "00 00 *" tanaan:time

proc tanaan:time {min hour week mont ye} {
 global tanaan
 set pvm [strftime "%d.%m"]
 set tiedot [tanaan:haetiedot -palauta $pvm]
 if {$tiedot==0} {set tiedot [tanaan:haetiedot -haewww $pvm]}
 if {$tiedot==0} {return 0} elseif {$tiedot=="-1"} {tanaan:time 00 00 00 00 00; return 0}
 set pvm [lindex [split [tanaan:_teepvm $pvm] :] 0]
 set p [lindex [split $pvm -] 2]
 set k [lindex [split $pvm -] 1]
 set v [lindex [split $pvm -] 0]
 set pvm "$p/$k/$v"
 set kpl [llength $tiedot]
 set act [join $tiedot ", "]
 set rivi ": Merkkip‰iv‰t ($pvm) : ($kpl) kpl : $act :"
 foreach i [channels] { if {![botonchan $i]||[lsearch $tanaan(kanavatei) [strlwr $i]]>=0} {continue} {
   if {[lsearch $tanaan(kanavat) [strlwr $i]]!="-1"||$tanaan(kanavat)==""} {putmsg $i "$rivi"}
  }
 } 
}

proc tanaan:pub {nick host hand chan text} {
 global tanaan pvmdb
 set chan [encoding convertto $chan]
 set text [encoding convertto $text]
 if {($tanaan(kanavat)=="")&&([lsearch [strlwr $tanaan(kanavatei)] [strlwr $chan]]!="-1")} {return 0}
 if {($tanaan(kanavat)!="")&&([lsearch [strlwr $tanaan(kanavat)] [strlwr $chan]]!="-1")} {return 0}
 if {$text!=""} {set pvm $text} {
  set pvm [lindex [split [tanaan:_teepvm ""] :] 0]; set pvm "[lindex [split $pvm -] 2].[lindex [split $pvm -] 1].[lindex [split $pvm -] 0]"
 }
 set cache 0
 #set tiedot [tanaan:haetiedot -palauta $pvm]
 set tiedot 0
 if {$tiedot==0} {set tiedot [tanaan:haetiedot -haewww $pvm]} {set cache 1}
 if {$tiedot==0} {putmsg $chan "P‰iv‰m‰‰r‰‰ll‰ ($pvm) ei merkkip‰ivi‰"; return 0} elseif {$tiedot=="-1"} {putmsg $chan "Sivusto ei (4s) vastaa, yrit‰ uudelleen"; return 0}
 set pvm [lindex [split [tanaan:_teepvm $text] :] 0]
 set p [lindex [split $pvm -] 2]
 set k [lindex [split $pvm -] 1]
 set v [lindex [split $pvm -] 0]
 set pvm "$p/$k/$v"
 if {$cache} {
  set kpl [llength $tiedot]
  set act [join $tiedot ", "]
  set rivi ": Merkkip‰iv‰t ($pvm) : ($kpl) kpl : $act : (cached)" 
 } else {
  set kpl [llength $tiedot]
  set act [join $tiedot ", "]
  set rivi ": Merkkip‰iv‰t ($pvm) : ($kpl) kpl : $act :"
 }
 putmsg $chan "$rivi" 
 return 1
}
proc tanaan:haetiedot {param {pvm ""}} {
 switch -- $param {
   -haewww	{tanaan:_haewww $pvm} 
   -palauta	{tanaan:_palauta $pvm}
   -info	{tanaan:_databaseinfo}
   default	{putlog "TANAAN: virhe switch rakenteessa, 'default', \$param == $param"; return -1}
 }
}
proc tanaan:_haewww {{_pvm ""}} {
 global tanaan pvmdb
 set url {http://www.lintukoto.net/lintukoto/tanaan/index.php?ts=}
 set pvm [tanaan:_teepvm $_pvm]
 set unx [lindex [split $pvm :] 1]
 append url $unx
 set html [tanaan:_haehtml $url]
 if {$html=="-1"} {return "-1"}
 set parsed [tanaan:_parsehtml $html]
 if {$parsed==0} {return 0} 
 if {[info exists pvmdb($unx)]} {return $pvmdb($unx)} {return 0}
}
proc tanaan:_palauta {_pvm} {
 global tanaan pvmdb
 tanaan:tietokannanlataus
 set pvm [tanaan:_teepvm $_pvm]
 set unx [lindex [split $pvm :] 1]
 set pvm [lindex [split $pvm :] 0]
 if {[info exists pvmdb($unx)]} {return $pvmdb($unx)} {return 0}
}
proc tanaan:tietokannanlataus {} {
 global tanaan pvmdb
 if {[info exists tanaan(tietokanta)]} {return 1}
 if {[file exists $tanaan(tiedosto)]} {
  set file [open $tanaan(tiedosto) r]; set raw [read -nonewline $file]; close $file
  foreach i [split $raw \n] {
   set unix [lindex [split $i |] 0]
   set act [lindex [split $i |] 1]
   if {[info exists pvmdb($unix)]} {lappend pvmdb($unix) $act} {set pvmdb($unix) $act}
  }
  set tanaan(tietokanta) 1
  return 1
 } else {return 0}
}
proc tanaan:_teepvm {pvm} {
 if {$pvm!=""} {
  set tmp [string map {. - / - " " -} $pvm]
  set pv [lindex [split $tmp -] 0]
  set kk [lindex [split $tmp -] 1]
  set vu [lindex [split $tmp -] 2]
  if {$vu==""} {set vu [strftime "%Y"]}
  set tmp "$vu-$kk-$pv"
 } else {
  set tmp [strftime "%Y-%m-%d"]
 }
 lappend tmp [clock scan "$tmp"]
 set tmp [join $tmp :]
 return $tmp
}
proc tanaan:_haehtml {url {ping ""}} {
 if {$ping==""} {set ping 4000}
 set tmp [http::config -useragent Mozilla]
 set tmp [http::geturl $url -timeout $ping]
 upvar #0 $tmp state
 if {$state(status)=="timeout"} {return -1} {return "$state(body)"}
}
proc tanaan:_parsehtml {html} {
 #regsub -all -- {\<(.*?)>} $i "" i
 set index [lsearch [split $html \n] {<caption>Tapahtumia seuraavan 7 p‰iv‰n aikana</caption>}]
 set endex [lsearch [split $html \n] {</table>}]
 if {$index=="-1"||$endex=="-1"} {return 0}
 set todo 0
 foreach i [lrange [split $html \n] $index $endex] {
  regsub -all -- {\<(tr.*?)>|\<(th.*?)>|\<(tr.*?)>|\<(caption.*?)>|\<(/td.*?)>|\<(.*?strong.*?)>|(.*?\&nbsp.*?)|</table>} $i "" i
  regsub -all -- {\<(.*?)>} $i "" i
  if {$i==""||[string length $i]==1} {continue}
  incr todo
  set i [string trimleft $i " "]
  switch -- $todo {
   1 {set pvm [split [tanaan:_lkdstr2unxtme $i] :]}
   2 {set act $i; if {[info exists taulu]} {lappend taulu "[list "$pvm" "$act"]"; set todo 0} {set taulu "[list "[list "$pvm" "$act"]"]"; set todo 0} }
  }
 }
 tanaan:_tallenna "[join $taulu \n]"
 return [join $taulu \n]
}
proc tanaan:_tallenna {taulu} {
 global tanaan pvmdb
 set file [open $tanaan(tiedosto) a]
 foreach i [split $taulu \n] {
  set unx [lindex [lindex $i 0] 0]
  set act [lindex $i 1]
  putlog "$unx <> $act"
  if {[info exists db($unx)]} {lappend db($unx) $act} {set db($unx) "[list $act]"}
 }
 foreach i [array names db] {
  if {[tanaan:_onjodb $i]} {continue}
  puts $file "$i|$db($i)"
  set pvmdb($i) $db($i)
 }
 close $file
 return 0
}
proc tanaan:_onjodb {unix} {
 global tanaan pvmdb
 if {[info exists pvmdb($unix)]} {putlog "ONJO pvmdb :ssa";return 1}
 set file [open $tanaan(tiedosto) r]
 set raw [read -nonewline $file]
 close $file
 foreach i [split $raw \n] {
  set unixtime [lindex [split $i |] 0]
  if {$unix==$unixtime} {putlog "ONJO filussa -> $i"; return 1}
 }
 return 0
}


proc tanaan:_lkdstr2unxtme {pvm} {
 set pvm [string map {. -} $pvm]
 set vv [lindex [split $pvm -] 2]
 set kk [lindex [split $pvm -] 1]
 set pv [lindex [split $pvm -] 0]
 set scanf $vv-$kk-$pv
 set unix [clock scan $scanf]
 return "$unix:$scanf"
}
