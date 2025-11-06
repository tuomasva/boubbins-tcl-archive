bind time - * feimit_time
bind pubm - * feimit_
proc feimit_ {nick host hand chan text} {
 global feimi
 if {$chan != "#carrols"} { return }
 if {[array names feimi] == ""} {
  if {[file exists feimit.txt]} {
   set file "[open feimit.txt r]"
   array set testi [list [gets $file]]
   close $file
  }
 }
 set 1 "[string tolower [lindex [split $text] 0]]"
 if {$1 == "!feimit"} {
  set arrayt "[array get feimi]"
  set i "-1"; set tmp ""
  while {$i <= [llength "$arrayt"]} {
   incr i 2
   lappend tmp "[lrange [split $arrayt] $i $i] [lrange [split $arrayt] [expr $i -1] [expr $i -1]]"
  }
  set tmp "[lrange $tmp 0 [expr [llength $tmp] - 2]]"
  set tmp "[join [lsort -decreasing -integer -index 0 $tmp]]"
  set i "-1"; set l "0"; set tnp ""
  while {$i < [llength "$tmp"]} {
   incr i 2; incr l
   set f "[lrange [split $tmp] $i $i]"
   if {$f != ""} {
    lappend tnp "$l. \002$f\002([lrange [split $tmp] [expr $i + 1] [expr $i + 1]])" 
   }
  }
  putserv "PRIVMSG $chan :Top10 highlightit @ $chan"
  putserv "PRIVMSG $chan :[lrange [split [join $tnp]] 0 19]"
  return
 }
 set nicks "[join [string tolower [chanlist $chan]]]"
 foreach i $nicks {
  if {[string length "$i"] >= "2"} {
   if {[string match -nocase "*$i*" "$text"]} {
    if {[info exists feimi($i)]} {
     incr feimi($i)
    } else {
     set feimi($i) "1"
    }
   }
  }
 } 
}
proc feimit_time {minute hour day month year} {
 global feimi
 if {$minute == "00" || $minute == "30"} {
  if {[array get feimi] == ""} { return }
  if {[file exists feimit.txt]} {
   exec rm feimit.txt
   set file "[open feimit.txt w]"
   puts $file "[array get feimi]"
   close $file
   return
  } else {
   set file "[open feimit.txt w]"
   puts $file "[array get feimi]"
   close $file
   return
  }
 }
}
