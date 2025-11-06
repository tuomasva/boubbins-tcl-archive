set nimip(file) "db/nimip.txt"

bind pub - !nimip nimip:pub
bind pub - !nimipäivä nimip:pub
bind pub - !nimippari nimip:pub
bind pub - !nimipparit nimip:pub
bind pub - !nimi nimip:pub

set nimip(kannut) ""

proc nimip:pub {nick host hand chan text} {
 set text [string tolower $text]
 global nimip
 if {[lsearch $nimip(kannut) $chan]=="-1"&&$nimip(kannut)!=""} {return 0}
 if {[strlwr $text]=="tyler"} {
  putmsg $chan "Nimipäivät(t) Jack @ [expr [rand 31] +1].[expr [rand 13] +1]"
  return 0
 }
 if {[strlwr $text]=="boubbin"} {
  putmsg $chan "everyday."
  return 0
 } 
 if {$text == ""} {
  set when [clock format [unixtime] -format "%d.%m"]
  set nimip(result) [getnimip 0 -nyt]
 } elseif {[string is alpha $text]} {
   set nimip(result) [getnimip $text 1]
 } else {
  if {[string length $text] < 5} { putmsg $chan "$nick: syötä muodossa pp.kk, ei p.k"; return 0 }
  set when "$text"
  set nimip(result) [getnimip $text 2]
 }
 if {$nimip(result) == 0} { putmsg $chan "Eioo."; return 0 }
 set nimi "[ekaisol [lindex [split $nimip(result) ::] 0]]"
 if {![info exists when]} { set when "[lindex [split $nimip(result) ::] 2]" }
 if {$nimip(result) == "::"} { putmsg $chan "Eioo."; return 0 }
 putmsg $chan "Nimipäivä(t) @ $when <> [lsort -unique $nimi]"
 unset nimip(result)
}
proc getnimip {text tyyli} {
 global nimip
 set aika "[clock format [unixtime] -format "%d.%m"]"
 set file [open $nimip(file) r]
 set names ""
 while {![eof $file]} {
  set line [string tolower [string map {/ .} [gets $file]]]
  set nimi [lindex [split $line ::] 0]
  set naika [lindex [split $line ::] 2]
  if {$tyyli == 1 && [lsearch [split $line ::] $text] != "-1"} {
   set names "$nimi"; break
  } elseif {$tyyli == 2 && $naika == "$text"} {
   lappend names "$nimi"
  } elseif {$tyyli == "-nyt" && [lsearch [split $line ::] $aika] != "-1"} {
   lappend names "$nimi"
  }
 }
 close $file
 return "[join $names]::$naika"
}
proc ekaisol {text} {
 if {[llength $text] > 1} {
  foreach i $text {
   lappend ntext "[string toupper [string index $i 0]][strlwr [string trimleft $i [string index $i 0]]]"
  }
 } else {
  set ntext "[string toupper [string index $text 0]][strlwr [string trimleft $text [string index $text 0]]]"
 }
 return "$ntext"
}

