set last(tiedosto) {/home/boubbin/public_html/last/}
set last(www) {/home/boubbin/public_html/last/}
set last(max) "100"
set last(min) "5"
set last(ignorechans) {
 "#kasvis*"
 "#eggdrop.*"
 "#help*"
}
set last(ignorenicks) {


}

bind pub - !last last:pub
bind pubm - "#*" last:keraa

proc last:pub {nick host hand chan text} {
 global last
 if {[lsearch $last(ignorechans) [strlwr $chan]]>=0} {return 0}
  if {[string is alpha $text]||![string is digit $text]||$text>$last(max)||$text<$last(min)} {
  putmsg $chan "$nick: anna haettavien rivien määrä, välillä 5 ja 100, esim 8"
  return 0
 } elseif {[last:teetiedosto $nick $host $hand "[strlwr $chan]" $text]} {
  putmsg $chan "www-palvelin on toistaiseksi poissa kÃ¤ytÃ¶stÃ¤"
  return 0
  putmsg $chan "Last-tiedosto valmis : http://bot.daug.net/~boubbin/last/kanavan.[string map {# %23} $chan].$text.viimeista.rivia.html :"
  return 1
 } else {
  set duration [duration [expr [unixtime] - [getchanjoin $::botnick $chan]]]
  putmsg $chan "$nick: en ole huomannut kenenkään puhuvan täällä sitten $duration.."
  return 0 
 }
}
proc last:keraa {nick host hand chan text} {
 global last lastchan lastchaninfo
 if {[isop $nick $chan]} {set nimi "@$nick"} elseif {[isvoice $nick $chan]} {set nimi "+$nick"} {set nimi "$nick"}
 set aika "([clock format [unixtime] -format "%H:%M:%S"])"
 set rivi "[lrange [split $text] 0 end]"
 if {[info exists lastchan($chan)]} {
  if {$lastchaninfo($chan)<$last(max)} {
   lappend lastchan($chan) "[list $nimi] [list "$aika $rivi"]"
   incr lastchaninfo($chan)
  } else {
   set whattoinsert "[list $nimi] [list "$aika $rivi"]"
   set lastchan($chan) [lrange [linsert $lastchan($chan) end $whattoinsert] 1 end]
   return 1
  }
 } else {
  set lastchan($chan) "[list [list "$nimi" "$aika $rivi"]]"
  set lastchaninfo($chan) "1"
 }
 return 1
}

proc last:teetiedosto {nick host hand chan text} {
 global last lastchan
 if {![info exists lastchan([strlwr $chan])]} {return 0}
 set file [open $last(tiedosto)kanavan.$chan.$text.viimeista.rivia.html w]
 puts $file "<head><title>Kanavan $chan $text viimeistä riviä</title></head>"
 puts $file {
  <font face="Verdana" size=2>
  <BODY BGCOLOR=#000000 TEXT=white LINK=#00D993 VLINK=#71C2FF ALINK=#2FFFBB>
 }
 set k $text
 while {$k>0} {
  incr k -1
  set i [join [lindex $lastchan([strlwr $chan]) end-$k]]
  set nimi [lindex [split $i] 0]
  set aika [lindex [split $i] 1]
  set rivi [join [lrange [split $i] 2 end]]
  puts $file "$aika &lt;$nimi\&gt; [join $rivi]<br>"
 }
 puts $file "<BR><BR><BR><BR>"
 puts $file "Tiedosto luotu : [clock format [unixtime] -format "%H:%M:%S %d/%m/%y"] <br>"
 puts $file "Tuottanut      : $::botnick @ $chan <br>"
 puts $file "Author         : boubbin, #tcl.fi @ QuakeNet <br>"
 close $file
 return 1
}
