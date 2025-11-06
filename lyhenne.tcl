set lyhenne(file) {db/lyhenne.db}

bind pub - !lyhenne lyhenne:pub
proc lyhenne:pub {nick host hand chan text} {
 global lyhenne
 if {![info exists lyhenne(db)]} {if {[lyhenne:dbload]<1} {putmsg $chan "db loading error :)"; return 0} }
 global lyhenteet
 if {[llength $text]==1} {
  set sana [strlwr $text]
  if {[info exists lyhenteet($sana)]} {
   set aito [lindex [split $lyhenteet($sana)] 0]
   set merk [lindex $lyhenteet($sana) 1]
   putmsg $chan "\[!] $sana ($aito) : $merk :"
  } else {putmsg $chan "\[!] ei löytynyt ($text)"; return 0}
 } elseif {[llength $text]==0} {
  putmsg $chan "\[?] db :ssa [lyhenne:dbload] lyhennettä"
  return 0
 }
}
proc lyhenne:dbload {} {
 global lyhenne lyhenteet
 set file [open $lyhenne(file) r]
 set raw [read -nonewline $file]
 set k 0
 foreach i [split $raw \n] {
  incr k
  set lyhenn [lindex [split $i |] 0]
  set merkitys [lindex [split $i |] end]
  set lyhenteet([strlwr $lyhenn]) "[list $lyhenn] [list $merkitys]"
 }
 return $k
}
