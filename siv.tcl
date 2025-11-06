set siv(tiedosto) "db/siv.txt"
set siv(kanavat) ""
set siv(triggeri1) "!siv"
set siv(triggeri2) "!sivadd"
set siv(oikat) "-|-"

bind pub $::siv(oikat) $::siv(triggeri1) siv:pub
bind pub $::siv(oikat) $::siv(triggeri2) sivadd:pub

proc sivadd:pub {nick host hand chan text} {
 global siv
 if {$text==""} {return 0}
 if {[lindex [split $text] 1]==""} {return 0}
 set sana [lindex [split $text] 0]
 set merkitys [lrange [split $text] 1 end]
 catch {exec grep $sana $siv(tiedosto)} grep
 if {$grep=="child process exited abnormally"} {
  set file [open $siv(tiedosto) a]
  puts $file "<p><a name=\"$sana\"><dfn>$sana</dfn></a> $merkitys"
  close $file
  putmsg $chan "ok."
  return 1
 } else {putmsg $chan "onjo vitu gaylord."; return 0}
}

proc siv:pub {nick host hand chan text} {
 if {![siv:kanavatarkistus $chan]} { return 0 }
 if {![llength $text]} {
  global siv
  set file [open $siv(tiedosto) r]; set r [read -nonewline $file]; close $file
  set k [llength [split $r \n]]
  putmsg $chan "$nick: Anna haettava sivistyssana (sanoja $k)"
  return 0
 }
 global siv
 set siv(sana) [string tolower [lindex [split $text] 0]]
 catch {exec grep $siv(sana) $siv(tiedosto)} grep
 if {$grep=="child process exited abnormally"} {putmsg $chan "\[?] Sanaa ei löytynyt"; return 0}
 if {[llength [split $grep \n]]==1} {
  regsub -all -nocase -- {\<(.*?)>} $grep "" kokorivi
  set sana [lindex [split $kokorivi] 0]
  set merkitys [lrange [split $kokorivi] 1 end]
  putmsg $chan "\[!] \"$sana\" :: [join [string trimright [string trimleft $merkitys " "] " "]] ::"
  return 1
 } else {
  set lista {}; set matched 0
  regsub -all -nocase -- {\<(.*?)>} $grep "" grep
  foreach i [split $grep \n] {
   set san [lindex [split $i] 0]
   if {[string match -nocase $san $siv(sana)]} {
    set kokorivi $i
    set sana [lindex [split $kokorivi] 0]
    set merkitys [join [lrange [split $kokorivi] 1 end]]
    foreach curline [longtextout $merkitys] {putmsg $chan "\[!] \"$sana\" :: $curline ::"}
    return 1
   } else {
    lappend lista [lindex [split $i] 0]
    incr matched
   }
  }
  if {$matched!=0} {
   if {$matched>10} {putmsg $chan "\[?] Löytyi yli 15 sanaa, tarkenna hakuasi (löytyi $matched)"; return 0}
   set lista [join $lista ,]
   putmsg $chan "\[?] Sanaa ei löytynyt, tarkoititko ($matched): $lista ?"; return 0
  } else {putmsg $chan "\[!] Löytyi enemmän kuin yksi, mutta todellisuudessa 0 (virhe)"; return 0}
 }
}
proc siv:kanavatarkistus {chan} {
 global siv
 if {$siv(kanavat)==""} {return 1}
 set chan [string tolower $chan]
 foreach i [string tolower $siv(kanavat)] {
  if {$i == "$chan"} { return 1 }
 }
 return 0
}
