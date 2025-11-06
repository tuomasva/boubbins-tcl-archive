set tanaan(trigger) "!tänään"
set tanaan(url) "http://lintukoto.net/lintukoto/tanaan/"
set tanaan(kanavat) ""
set tanaan(kanavatei) "#klf100mhz #eggdrop.fi #matsi #help #help.script #eggdrop.support #tcl #script.fi"
set tanaan(tiedosto) "db/tanaan.txt"

package require http

bind pub - $::tanaan(trigger) tanaan:pub
bind time - "00 00 *" tanaan:time

proc tanaan:pub {nick host hand chan text} {
 global tanaan
 set chan [encoding convertto $chan]
 set text [encoding convertto $text]
 if {($tanaan(kanavat)=="")&&([lsearch [strlwr $tanaan(kanavatei)] [strlwr $chan]!="-1")} {return 0}
 if {($tanaan(kanavat)!="")&&([lsearch [strlwr $tanaan(kanavat)] [strlwr $chan]!="-1")} {return 0}
 set tiedot [tanaan:haetiedot -palauta $pvm]
 if {$tiedot==0} {set tiedot [tanaan:haetiedot -haewww $pvm}
 putmsg blaablaa "tiedot"
 return 1
}
proc tanaan:haetiedot {param {pvm ""}} {
 swtich -- $param {
   -tarkistus	{tanaan:_tarkitus}   	# tarkista onko tiedot ajanatasalla
   -haewww	{tanaan:_haewww $pvm}	# nouda info, kaikki keinot sallittu
   -palauta	{tanaan:_palauta $pvm} 	# palauta haetun päivän tiedot
   -info	{tanaan:_databaseinfo} 	# tietoja db :stä ja muusta sekavasta :)
   default	{putlog "TANAAN: virhe switch rakenteessa, 'default', \$param == $param"; return -1}
 }
}
proc tanaa:_haewww {{_pvm ""}} {
 global tanaan
 set pvm [tanaan:teepvm $_pvm]
 set unx [lindex [split $pvm :] 1]
 set url {http://www.lintukoto.net/lintukoto/tanaan/index.php?ts=}
 append url $unx
 
 
}

proc tanaan:_palauta {_pvm} {
 global tanaan pvmdb
 tanaan:tietokannanlataus
 set pvm [tanaan:teepvm $_pvm]
 set unx [lindex [split $pvm :] 1]
 if {[info exists pvmdb($unx)]} {
  return "$pvm"
 } else {return 0}
}
proc tanaan:tietokannanlataus {} {
 global tanaan pvmdb
 if {[info exists tanaan(tietokanta)]} {return 1}
 if {[file exists $tanaan(tiedosto)]} {
  set file [open $tanaan(tiedosto) r]; set raw [read -nonewline $file]; close $file
  foreach i [split $raw \n] {
   set unx [lindex [split $i |] 1]
   set pvm [lindex [split $i |] 0]
   set act [lindex [split $i |] 2]
   if {[info exists pvmdb($unx)]} {lappend pvmdb($unx) $act} {set pvmdb($unx) $act}
  }
  set tanaan(tietokanta) 1
  return 1
 } else {return 0}
}
proc tanaan:teepvm {pvm} {
 if {$pvm!=""} {
  set tmp [string map {. - / - " " -} $pvm]
  set pv [lindex [split $tmp -] 0]
  set kk [lindex [split $tmp -] 1]
  set vu [strftime "%Y"]
  set tmp "$vu-$kk-$pv"
 } else {
  set tmp [strftime "%Y-%m-%d"]
 }
 lappend tmp [clock scan "$tmp"]
 set tmp [join $tmp :]
 return $tmp
}

proc pub:tanaan {nick host hand chan text} {
 global tanaan items
 if {$tanaan(kanavat)!=""} {
  set k 0
  foreach i $tanaan(kanavat) {
   if {[strlwr $chan]==$i} {set k 1; break}
  }
  if {!$k} {return 0}
 }
 if {[llength $tanaan(kanavatei)]==1&&[string match -nocase $tanaan(kanavatei) [strlwr $chan]]} {
  return 0
 } elseif {[llength $tanaan(kanavatei)]} {
  foreach i $tanaan(kanavatei) {
   if {[string match -nocase $i [strlwr $chan]]} {return 0}
  } 
 }
 set nfo [geturl $tanaan(url)]
 upvar #0 $nfo state; set continue 0; set take 0; set num 0
 array unset items
 foreach i [split $state(body) \n] {
  if {$continue>0} {incr continue -1; continue}
  if {[string match "*>Tänään!<*" $i]} {set continue 1; set take 1; continue}
  if {$take==1} {regsub -all -- {\<(.*?)>} $i "" i; incr num; set items($num) $i; set take 0; continue}
 }
 return 1
}
proc tanaan:haehtml {url} {
 set tmp [http::config -useragent Mozilla]
 set tmp [http::geturl $url]
 return "$tokeni"
}
