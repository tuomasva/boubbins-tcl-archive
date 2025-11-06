
bind time - "*" syndet:time
bind pub - !syndet syndet:pub

proc syndet:time {mins hours day month year} {
 return 0
}

proc syndet:pub {nick host hand chan text} {
 if {![botisop $chan]} {return 0}
 if {$hand==""||$hand=="*"} {putnotc $nick "En tunne sinua"; return 0}
 set param [strlwr [lindex [split $text] 0]]
 if {[syndet:onparam $param]} {
  if {$param=="-poista"} {
   setuser $hand xtra syndet "0"
   putnotc $nick "Syntymäpäivät poistettu"
   return 0
  } elseif {$param=="-ilmoita"} {
   set tila [getuser $hand xtra syndetilm]
   if {$tila==1} {setuser $hand xtra syndetilm 0} {setuser $hand xtra syndetilm 1}
   putnotc $nick "Ilmoituksen tila vaihdettiin"
   return 0
  }  
 } elseif {$text==""} {
  set pvm [getuser $hand xtra syndet]
  if {$pvm==0||$pvm==""} {putnotc $nick "Et ole asettanut päivämäärää, aseta se esim komennolla -> !syndet 4.12.1985"; return 0}
  set handle $hand
  set unixtime [lindex [split [syndet:teepvm $pvm] :] end]
  set secs [expr [unixtime]-$unixtime]
  set vuodet [expr $secs/60/60/24/365.0]
  if {[string match *.* $vuodet]} {set vuodet [lindex [split $vuodet .] 0].[string range [lindex [split $vuodet .] end] 0 1]}
  set pvmf [join [lrange [split $pvm .] 0 1] .]
  set secs [lindex [split [syndet:teepvm [strftime %d.%m]] :] end]
  set secs [expr [unixtime]-$secs]
  set aikaa [_duration $secs]
  set vuodet1 [lindex [split [syndet:teepvm [strftime %d.%m]] -] 0]
  set vuodet2 [lindex [split $pvm .] end]
  set ika [expr ($vuodet1+1)-$vuodet2]
  set pvmtuleva [join [lrange [split $pvm .] 0 1] .].[expr $vuodet1 + 1]
  set secs [lindex [split [syndet:teepvm $pvmtuleva] :] end]
  set secs [expr $secs-[unixtime]]
  set aikaa [_duration $secs]
  putmsg $chan ": Henkilön ($handle) $ika-vuotis syntymäpäivät @ $pvmf : Aikaa siihen $aikaa : Hän on nyt ($vuodet)v vanha"
  return 0
 } elseif {[onchan $param $chan]||[validuser $param]} {
  if {[nick2hand $nick]!="*"||[nick2hand $nick]!=""} {set hand [nick2hand $param]} {set hand $param}
  set pvm [getuser $hand xtra syndet]
  if {$pvm==0||$pvm==""} {putnotc $nick "Henkilö ei ole asettanut syntymäpäiväänsä"; return 0}
  set handle $hand
  set unixtime [lindex [split [syndet:teepvm $pvm] :] end]
  set secs [expr [unixtime]-$unixtime]
  set vuodet [expr $secs/60/60/24/365.0]
  if {[string match *.* $vuodet]} {set vuodet [lindex [split $vuodet .] 0].[string range [lindex [split $vuodet .] end] 0 1]}
  set pvmf [join [lrange [split $pvm .] 0 1] .]
  set secs [lindex [split [syndet:teepvm [strftime %d.%m]] :] end]
  set secs [expr [unixtime]-$secs]
  set aikaa [_duration $secs]
  set vuodet1 [lindex [split [syndet:teepvm [strftime %d.%m]] -] 0]
  set vuodet2 [lindex [split $pvm .] end]
  set ika [expr ($vuodet1+1)-$vuodet2]
  set pvmtuleva [join [lrange [split $pvm .] 0 1] .].[expr $vuodet1 + 1]
  set secs [lindex [split [syndet:teepvm $pvmtuleva] :] end]
  set secs [expr $secs-[unixtime]]
  set aikaa [_duration $secs]
  putmsg $chan ": Henkilön ($handle) $ika-vuotis syntymäpäivät @ $pvmf : Aikaa siihen $aikaa : Hän on nyt ($vuodet)v vanha"
  return 0
 } else {
  if {![string match *.*.???* $text]} {putnotc $nick "Anna pvm muodossa (esim) 24.12.1985"; return 0}
  set pvm [lindex [split [syndet:teepvm $text] :] 0]
  set pv [lindex [split $pvm -] 2]
  set kk [lindex [split $pvm -] 1]
  set vv [lindex [split $pvm -] 0]
  setuser $hand xtra syndet "$pv.$kk.$vv"
  putnotc $nick "Ok, päivä tallessa. Jos haluat ilmoituksen kun täytät vuosia -> !syndet -ilmoitus"
  return 1
 }
}
proc syndet:onparam {param} { if {[string match -nocase "-*" $param]} {return 1} {return 0} }
proc syndet:teepvm {pvm} {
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
proc _duration {seconds} {
 set tmp [string map {. ""} $seconds]
 if {![string is digit $tmp]} {return "error: ($tmp) should be _duration seconds"; return 0}
 set duration [duration $seconds]
 set duration [string map {" years" "y " " year" "y " " weeks" "w " " week" "w " " days" "d " " day" "d " hour" "h " " hours" "h " " minutes" "m " " minute" "m " " seconds" "s " "second " "s "} $duration]
 set duration [string trimright $duration]
 return $duration
 # 68 years 5 weeks 3 hours 14 minutes 7 seconds
}

