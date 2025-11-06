set ::tarkasta_kanava "#carrols"

bind raw - 366 tarkasta:raw366
bind pub - !tarkasta tarkasta:pubm

proc tarkasta:seulonta {} {
 set op 0;set voice 0;set reg 0;set bot ""
 foreach i "[chanlist $::tarkasta_kannu]" {
  if {[string length $i] == 1} { lappend bot $i }
  if {[isop $i $::tarkasta_kannu]} {
   incr op
  } elseif {[isvoice $i $::tarkasta_kannu]} {
   incr voice
  } else { incr reg }
 }
 tarkasta:julkaise "$op" "$voice" "$reg" "$bot"
}

proc tarkasta:julkaise {o v r b} {
 set kesto "[expr [unixtime] - $::tarkasta_aika]"
 if {$b != ""} {
  putserv "PRIVMSG $::tarkasta_kanava ::: Kanava $::tarkasta_kannu tarkastettu, kesto $kesto\s :: Opit(@) $o, Voicet(+) $v, Reg(n/a) $r :: Kanavalla oli seuraavat Quakenetin botit > $b ::"
 } else {
  putserv "PRIVMSG $::tarkasta_kanava ::: Kanava $::tarkasta_kannu tarkastettu, kesto $kesto\s :: Opit(@) $o, Voicet(+) $v, Reg(n/a) $r :: Kanavalla ei ole Quakenetin botteja ::"
 }
 utimer 10 tarkasta:huolto
 return 1
}
proc tarkasta:huolto {} {
 channel remove $::tarkasta_kannu
 unset ::tarkasta_kannu
}

proc tarkasta:raw366 {server numeric text} {
 if {[info exists ::tarkasta_kannu]} {
  set 1 [lindex [split $text] 1]
  if {$1 == "$::tarkasta_kannu"} {
   utimer 5 tarkasta:seulonta
  } else { putlog "$1" }
 } else { putlog "vittu" }
}


proc tarkasta:pubm {nick host hand chan text} {
 if {[string tolower $chan] == "$::tarkasta_kanava"} {
  set alustus "[tarkasta:alusta "$nick" "$chan" $text"]"
  if {$alustus == 1} {
   set ::tarkasta_kannu [lindex [split $text] 0]
   set ::tarkasta_nick [lindex [split $text] 1]
   set ::tarkasta_aika [unixtime]
   putserv "PRIVMSG $chan ::: Tarkastetaan kanavaa $::tarkasta_kannu, odota... ::"
   channel add $::tarkasta_kannu
   return 1
  } else {
   if {$alustus == 2} {
    tarkasta:virhe:oikat "$chan" "$nick"
    return 0
   } elseif {$alustus == 3} {
    tarkista:virhe:sanat "$chan" "$nick"
    return 0
   }
  }
 }
}


proc tarkasta:alusta {nick chan text} {
 if {[isop $nick $chan] || [isvoice $nick $chan] || [matchattr "[nick2hand $nick]" |v&o $chan]} {
  if {[llength $text] >= 1} {
   return 1
  } else { return "3" }
 } else { return "2" }
}

