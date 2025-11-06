putlog "botstatus.tcl : Alustetaan..."
# filu johon kirjotetaan
set bots(tiedosto) "/home/boubbin/kaijakoo/statusbot.txt"

# komento jokaa antaa tiedot oerista
set bots(info) "bstats"

# v‰h‰ muuttujien asetteluu.

set bots(bottientiedot) {
 "Lortto *!finlandia@lagnet.org"
 "Pluto *!*@plutobot.users.quakenet.org"
 "Sisapiiri *!*@sisapiiri.users.quakenet.org"
 "Iso-Nalle *!luurila@vitun.net"
 "Khailek *!watti@southpark.cx"
 "Leego *!djmental@htklx2.htk.fi"
 "Nubi *!emperor@emperor.equnet.org"
 "FireOer *!*@firepower.users.quakenet.org"
 "MaxPayne MaxPayne!maxzz@baana-62-44-229-58.dsl.phnet.fi"
 "Sotaherra *!zargan@ultimate.superco.ws"
}
bind notc - * bots:notc
proc bots:notc {nick host hand text target} {
 global bots
 if {[isbotnick $target]&&0==1} {
  if {[matchattr $hand |M #finlandia.bots]} {
   setuser [nick2hand $nick] xtra bstats [lindex [split $text] 12]
   setuser [nick2hand $nick] xtra btime [unixtime]
   incr bots(notcget)
  }
  if {$bots(notcget)==$bots(waitfor)} {
   unset bots(notc)
   set stats [bots:getbstats]
   putmsg #finlandia.bots ":: Bottien ([bots:status]) kanavatilanne ::"
   set chans 0
   foreach i $stats {
    putmsg #finlandia.bots "Botti: [lindex [split $i] 0], kanavat ([lindex [split $i] end])"
    incr chans [lindex [split $i] end]
   }
   set average "[expr round($chans / [llength [chanlist #finlandia.bots |M]])]"
   putmsg #finlandia.bots "Yhteens‰ ($chans) kanavaa. Keskim‰‰rin ($average) per botti"
  }
 }
}
proc bots:getbstats {} {
 global bots
 set sortformat {}
 foreach i $bots(bottientiedot) {
  set handle [lindex [split $i] 0] 
  set bstats [getuser $handle xtra bstats]
  if {$bstats==""} { set bstats 0 }
  lappend sortformat [list $handle $bstats]
 }
 putlog "$sortformat"
 set sorted [lsort -increasing -integer -index 1 $sortformat]
 return "$sorted"
}
bind pub - !kanavat bots:pubkanavat
proc bots:pubkanavat {nick host hand chan text} {
 global bots
 if {$chan=="#finlandia.bots"&&([isop $nick $chan]||[iso $nick $chan]||[isvoice $nick $chan])} {
  bots:checkbots
  set k {}
  set bots(waitfor) "[llength [chanlist #finlandia.bots |M]]"
  foreach i [chanlist #finlandia.bots |M] {
   lappend k $i
  }
  set format [join $k ,]
  set bots(notcbot) {}
  set bots(notc) "1"
  set bots(notcget) "0"
  putlog "$format"
  putmsg $chan "Ker‰t‰‰n tiedot... saattaa kest‰‰ useita sekuntteja"
  putmsg $format "bstats"
 }
}
bind pub - !status bots:pubstatus
proc bots:pubstatus {nick host hand chan text} {
 if {$chan=="#finlandia.bots"&&([isop $nick $chan]||[iso $nick $chan]||[isvoice $nick $chan])} {
  bots:checkbots
  putmsg $chan "Online status: [bots:status]"
  return 0
 }
}
bind join - "#finlandia.bots *" bots:join 
proc bots:join {nick host hand chan} {
 if {[isbotnick $nick]} {
  bots:checkbots
  #utimer 20 bots:status
  putlog "botstatus.tcl : Liityttiin kanavalle #finlandi.bots, tarkistetaan 20 sekunnin p‰‰st‰ bottien status."
 }
}
proc bots:status {} {
 global bots
 set bots(onlinestatus) "[llength [chanlist #finlandia.bots |M]]/[llength $bots(bottientiedot)]"
 return "$bots(onlinestatus)"
}

proc bots:checkbots {} {
 putlog "botstatus.tcl : tarkistetaan botit..."
 foreach i $::bots(bottientiedot) {
  global bots
  set bnick [lindex [split $i] 0]
  set bhost [lindex [split $i] 1]
  if {![validuser $bnick]} {
   adduser $bnick $bhost
   chattr $bnick |M #finlandia.bots
   putlog "botstatus.tcl : Lis‰ttiin ($bnick) hostilla ($bhost), oikeuksilla (M)" 
  } else {continue}
 }
 putlog "botstatus.tcl : botit tarkastettu, [llength $bots(bottientiedot)] bottia"
}
