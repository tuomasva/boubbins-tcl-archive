set wanha(kanava) "#suomi"
set wanha(nodomain) "1"
set wanha(tiedosto) "db/wanha.$wanha(kanava).db"

set wanha(ignore) {
 "*google.*"
 "*boubbin.daug.net*"
 "*finlandi.daug.net*"
 "*aapeli*"
 "*microgames*"
 "*ilta*lehti.fi*"
 "*ilta*sanomat.fi*"
}


bind pub - !wanha wanha:stat
bind pubm - "#% *" wanha:pubm

proc wanha:stat {nick host hand chan text} {
 global wanha
 set file [open $wanha(tiedosto) r]
 set data [read -nonewline $file]
 close $file
 putmsg $chan "Er‰‰ntyneit‰ urleja [llength $data]kpl"
 return 0
}

proc wanha:pubm {nick host hand chan text} {
 global wanha
 if {![string equal -nocase $chan $wanha(kanava)]} {return 0}
 if {[isurl $text]} {
  set url [isurl "$text" "url"]
  foreach i $wanha(ignore) { if {[string match -nocase $i $url]} {return 0} }
  if {$wanha(nodomain)==1&&[nodomain $url]} {
   if {[iswanha $url]} {
    set line [iswanha $url nfo]
    set url [lindex $line 0]
    set who [lindex $line 1]
    set unx [lindex $line 2]
    set cnt [lindex $line 3]
    wanhailmoita $nick $line $who $unx $cnt
    wincr $url
   } else {
    set line "$url\,$nick\,[unixtime],0"
    set file [open $wanha(tiedosto) a+]
    puts $file $line
    close $file
   }
  } else {
   return 0
  }
 } else {return 0} 
}

proc isurl {text {param ""}} {
 global wanha
 if {$param==""} {
  foreach i [split $text] {
   if {[regexp -nocase {(http://www.)[A-Za-z0-9]{1,}\.[A-Za-z0-9]{1,}.*?\s?|(http://[^www\.])[A-Za-z0-9]{1,}\.[A-Za-z0-9]{1,}.*?\s?|(www.)[A-Za-z0-9]{1,}\.[A-Za-z0-9]{1,}.*?\s?} $text]} {
    return 1
   } else {continue} 
  }
 } elseif {$param=="url"} {
  foreach i $text {
   set yeah "[regexp -nocase -inline {(http://www.)[A-Za-z0-9]{1,}\.[A-Za-z0-9]{1,}.*?\s?|(http://[^www\.])[A-Za-z0-9]{1,}\.[A-Za-z0-9]{1,}.*?\s?|(www.)[A-Za-z0-9]{1,}\.[A-Za-z0-9]{1,}.*?\s?} $i]"
   if {$yeah!=""} {
    set url [lindex [join $yeah] 0]
    break
   } else {return 0}
  }
  return "$url"
 }
 return 0
}
proc nodomain {url} {
 if {[regexp -nocase {/.+?} $url]} {return 1} else {return 0}
}
proc iswanha {url {param ""}} {
 global wanha
 catch {exec grep $url $wanha(tiedosto)} grep
 if {$grep=="child process exited abnormally"} {
  return 0
 } else {
  foreach i [split $grep] {
   set line [join [split $i ,]]
   if {[lindex $line 0]==$url} {
    if {$param==""} {return 1} else {return "$line"}
   }
  }
  return 0
 } 
}
proc wanhailmoita {nick url who unixtime sanottu} {
 global wanha
 set pvm [clock format $unixtime -format "%d/%m/%y %H:%M"]
 incr sanottu
 putmsg $wanha(kanava) "$nick: wanha! [n2f $sanottu] er‰‰ntyminen! Er‰‰ntyi $pvm @ $wanha(kanava) (c) $who" 
}
proc n2f {numero} { 
 switch $numero {
  1 {return "Ensimm‰inen"}
  2 {return "Toinen"}
  3 {return "Kolmas"}
  4 {return "Nelj‰s"}
  5 {return "Viides"}
  6 {return "Kuudes"}
  7 {return "Seitsem‰s"}
  8 {return "Kahdeksas"}
  9 {return "Yhdeks‰s"}
  10 {return "Kymmenes"}
  default {return "$numero\."}
 }
}
proc wincr {url} {
 global wanha
 set file [open $wanha(tiedosto) r]
 set data [read -nonewline $file]
 close $file
 set fil3 [open wanha.db.tmp w]
 foreach i $data {
  set line [join [split $i ,]]
  set urli [lindex $line 0]
  if {$urli==$url} {
   set who [lindex $line 1]
   set unx [lindex $line 2]
   set cnt [lindex $line 3]
   incr cnt
   set lne "$url\,$who\,$unx\,$cnt"
   puts $fil3 $lne
   continue
  } else {
   puts $fil3 $i
  }
 }
 close $fil3
 exec mv wanha.db.tmp $wanha(tiedosto)
 return 1
}
