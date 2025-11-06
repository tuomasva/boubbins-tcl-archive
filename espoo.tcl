set splt(file) "db/splt.db"
set splt(chan) "#do2"

bind pub - !mukaan splt:mukaan
bind pub - !gedauttii splt:gedaut
bind pub - !mukana splt:mukana


proc splt:gedaut {nick host hand chan text} {
 global splt
 if {[file exists $splt(file)]} {set file [open $splt(file) r]; set db [read -nonewline $file]} {return 0}
 set file2 [open $splt(file).new a]
 set poistettu 0
 if {$text!=""} {set look [lindex [split $text] 0]} {set look $nick}
 foreach i [split $db \n] {
  if {[strlwr $look]==[strlwr $i]} {set poistettu 1; continue} {puts $file2 $i}
 }
 close $file
 close $file2
 file delete $splt(file)
 file rename $splt(file).new $splt(file)
 if {$poistettu} {
  putmsg $chan "toi kaveri $look o nyt gedautis."
 } else {putmsg $chan "Hei Eine baby, miten voi gedauttaa jos eioo ees listal yo?"}
}

proc splt:mukana {nick host hand chan text} {
 global splt
 if {[strlwr $chan]=="$splt(chan)"} {
  if {[file exists $splt(file)]} {set file [open $splt(file) r]; set db [read -nonewline $file]; close $file} {putmsg $chan "eio ket‰‰ viel."; return 0}
  set db1 {}
  foreach i $db {
   if {[onchan $i $chan]} {
    set len [string length $i]
    set randchr [rand $len]
    if {!$randchr} {set randchr 1}
    set nic [string replace $i $randchr $randchr *]
    lappend db1 $nic
   } else {lappend db1 $i}
  }
  putlog $db1
  foreach curline [longtextout $db1] {putmsg $chan "Ilmoittautunu laivalle([llength $curline]) :: $curline ::"}
  return 1
 } else {return 0}
}

proc splt:mukaan {nick host hand chan text} {
 global splt
 if {[strlwr $chan]=="$splt(chan)"} {
  if {$text==""} {
   set file [open $splt(file) a+]; seek $file 0 start
   set db [split [read -nonewline $file] \n]
   if {[lsearch [strlwr $db] [strlwr $nick]]!="-1"} {
    putmsg $chan "soot jo mukan, mont kertaa haluut laivalle gay?"; close $file; return 0 
   } else {
    puts $file $nick
    close $file
    putmsg $chan "oot mukana, ilmottautunu [expr [llength $db] +1]"
    return 1
   }
  } else {
   set look [lindex [split $text] 0]
   set file [open $splt(file) a+]; seek $file 0 start
   set db [split [read -nonewline $file] \n]
   if {[lsearch [strlwr $db] [strlwr $look]]!="-1"} {
    putmsg $chan "se gay onjo mukan, mont kertaa se haluu laivalle?"; close $file; return 0
   } else {
    puts $file $look
    close $file
    putmsg $chan "se on mukana, ilmottautunu [expr [llength $db] +1]"
    return 1
   }
  }
 }
}
