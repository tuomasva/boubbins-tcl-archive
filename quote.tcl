set quote(kanava) {#do2}
set quote(tiedosto) "db/do2.quotet"
set quote(db) "0"

bind pub - -quote quote:pub
bind pub - -lisää quote:add
bind pub - -quotet quote:info
#bind pub - -poista quote:del
bind pub - -etsi quote:etsi

proc quote:etsi {nick host hand chan text} {
 global quote
 if {$text==""} {putmsg $chan "eti ite."; return 0}
 set temp [getquote "etsi" "$text"]
 if {[llength $quote(r)]>20} {putmsg $quote(kanava) "löyty yli 20 riviä ([llength $quote(r)]), tarkenna."; return 1}
 if {[llength $quote(r)]>1} { putmsg $quote(kanava) "löyty [llength $quote(r)] riviä, numerot [join [lrange $quote(r) 0 end-1] ,] ja [lindex $quote(r) end]"; return 1}
 if {[llength $quote(r)]==1} {putmsg $quote(kanava) "[join [split $quote(t) §]]"; return 1}
 putmsg $quote(kanava) "Adbul, ei ole."; return 0
 return 0
}

proc quote:info {nick host hand chan text} {
 global quote 
 if {[strlwr $chan]!="$quote(kanava)"} {return 0}
 set kpl [expr [getquoteord] - 1]
 putmsg $chan "Quoteja $kpl"
 return 0
}

proc quote:add {nick host hand chan text} {
 global quote
 if {[strlwr $chan]!="$quote(kanava)"} {return 0}
 if {[matchattr $hand o|o $chan]||[isop $nick $chan]} {
  set i [getquoteord]
  set file [open $quote(tiedosto) a]
  set line "($i)§$text§(c)§$nick§@§[clock format [unixtime] -format %d/%m/%y]"
  puts $file $line
  close $file
  putmsg $quote(kanava) "yeah."
  return 1
 } else {return 0}
}

proc quote:pub {nick host hand chan text} {
 global quote
 if {[strlwr $chan]!="$quote(kanava)"} {return 0}
 if {$text==""} {putmsg $::quote(kanava) "[getquote random]"; return 0}
 if {[string is digit $text]} {putmsg $quote(kanava) "[getquote $text]"; return 0}
 if {[strlwr "$text"]=="vanhin"} {quote:vanhin; return 0}
 if {[strlwr "$text"]=="uusin"} {quote:uusin; return 0}
 return 0
}

proc getquote {type {text ""}} {
 global quote
 if {$type=="random"} {
  set file [open $quote(tiedosto) r]
  set lines [split [read -nonewline $file] \n]
  set ln [llength $lines]
  set random [rand $ln]
  set line [lindex $lines $random]
  unset random ln lines
  close $file
  return "[join [split $line §]]"
 } elseif {[string is digit $type]} {
  set file [open $quote(tiedosto) r]
  set lines [split [read -nonewline $file] \n]
  set quo [lindex $lines [expr $type - 1]]
  return "[join [split $quo §]]" 
 } elseif {$type=="etsi"} {
  set file [open $quote(tiedosto) r]
  set lines [split [read -nonewline $file] \n]
  set quote(x) 0; set quote(r) {}; set quote(t) 0
  foreach i $lines {
   incr quote(x)
   if {[string match -nocase $text $i]} {lappend quote(r) $quote(x); set quote(t) $i}
  }
  close $file
  if {[llength $quote(r)]>20} {return 20}
  if {[llength $quote(r)]>1} {return 2}
  if {[llength $quote(r)]==1} {return 1}
  if {$quote(r)==0} {return 0}
 }
}
proc getquoteord {} {
 global quote
 set file [open $quote(tiedosto) r]
 set lines [split [read -nonewline $file] \n]
 close $file
 return "[expr [llength $lines] + 1]"
}
