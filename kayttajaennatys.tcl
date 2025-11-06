
set ::ennatys(triggeri) "!enn‰tys"
set ennatys(kanavat) ""
set ennatys(ilmkanavat) "#carrols #helitr #mieshuara #haunted"

bind join - * kayttajaennatys:join
bind pub f|f $::ennatys(triggeri) kayttajaennatys:pub

proc kayttajaennatys:join {nick host hand chan} {
 if {![validuser !kannu]} { adduser !kannu }
 if {[isbotnick $nick]} { return 0 }
 set chan [string tolower $chan]
 if {![ennatyschancheck $chan]} { return 0 }
 set nytkannul "[getusernumber $chan]"
 set kannuenkat "[getmaxusers $chan]"
 if {$nytkannul > "$kannuenkat" && $nytkannul != "$kannuenkat"} { 
  setnewchanrecord "$chan" "$nytkannul"
  kannuenkkailmoitus $chan; return 1
 } else { return 0 }
}

proc kayttajaennatys:pub {nick host hand kanava text} {
 set kanava [string tolower $kanava]
 set text [string tolower $text]
 set enkka [getusernumber $kanava]
 set tiedot "[getuser !kannu XTRA $kanava\TIEDOT]"
 set aika [clock format $tiedot -format "%d/%m/%y %H:%M:%S"]
 set days [expr [expr [expr [expr [unixtime] - $tiedot] / 60] / 60] / 24]
 putmsg $kanava ":: Kanavaenn‰tys $enkka :: Ylittyi $days p‰iv‰‰ sitten (@ $aika) ::"
 return 1
}
proc kannuenkkailmoitus {kanava} {
 foreach i $::ennatys(ilmkanavat) {
  if {$i == "$kanava"} {
   set enkka [getmaxusers $kanava]
   set tiedot "[getuser !kannu XTRA $kanava\TIEDOT]"
   if {[llength $tiedot] == 0} { set tiedot [unixtime] }
   set aika [clock format $tiedot -format "%d/%m/%y %H:%M:%S"]
   set days [expr [expr [expr [expr [unixtime] - $tiedot] / 60] / 60] / 24]
   putmsg $kanava ":: Kanava enn‰tys $enkka k‰ytt‰j‰‰ :: Viimeksi ylittynyt $days p‰iv‰‰ sitten (@ $aika) ::"
  }
 }
}
proc setnewchanrecord {kanava number} {
 if {[validchan $kanava] && [botonchan $kanava]} {
  setuser !kannu XTRA $kanava $number
  setuser !kannu XTRA $kanava\TIEDOT "[unixtime]"
  return 1
 } else { putlog "Virhe k‰ytt‰j‰enn‰tys.tcl :: Uusi enn‰tys tuli, mutta botti ei ole kanavalla tai kanavaa ei ole ::"; return 0 }
}
proc getusernumber {chan} {
 if {[validchan $chan] && [botonchan $chan]} {
  return "[llength [chanlist $chan]]"
 } else { return 0 }
}
proc getmaxusers {chan} {
 if {[validchan $chan]} {
  set maksimi "[getuser !kannu XTRA $chan]"
  if {$maksimi != ""} {
   return "$maksimi"
  } else { return 0 }
 } else { return 0 }
}
proc ennatyschancheck {chan} {
 if {[validchan $chan]} {
  if {$::ennatys(kanavat) == ""} { return 1 }
  foreach i $::ennatys(kanavat) {
   if {$i == "$chan"} { return 1 }
  }
 } else { return 0 }
 return 0
}
