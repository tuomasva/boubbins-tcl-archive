# kannu?
set kirjota(kannu) "#carrols"

# tiedosto
set kirjota(tiedosto) "/home/boubbin/public_html/nickit.txt"

# kui usein päiuvitetään? (kaksi numeroinen luku, vastaa minuuttei)
set kirjota(update) "10"

# mitä tietoi sinne filuu? (laita aina 1 jos haluut sen sinne filuu)
set kirjota(prefix) "1"
set kirjota(hostii) "0"

# laitetaax nick sinne jos sen nickin pituus on 1 (L Q S...)
set kirjota(quakenetservice) "1"

# laitetaax botin oma nickki listaan?
set kirjota(botnick) "1"

# laita tähän kaikki nickit jotka ignoretaan, sillee ettet haluu niit siihe listaa (eroteltu väleilla)
set kirjota(ignore) ""

# laitetaax kellonaika ja pvm filun loppuu? (laita aina 1 jos haluut)
set kirjota(time) "1"
set kirjota(ppvm) "1"


# sortataanko listi? (vie pikkasen enemmän cputa, mut ei oikeesti paljoo ees, jos sul on joku 166mhz niin kandee sit harkita)
# eli et eka opit sit voicet sit regularit? (jos haluut et sortataa, laita 1)
set kirjota(sortataaxxxxxxxx) "1"


#######################################################3333
#
#
# end of c0nf you mothafuckeah.
#
#####################################################3

#bind pub n !kirjota kirjota:nickit:pub
bind time - "*" kirjota:nickit:time

#proc kirjota:nickit:pub {nick host hand chan text} {
# global kirjota
# if {$chan != "$kirjota(kannu)"} { return 0 }
# if {[kirjota:tiedosto] == 1} { return 1 }
#}

proc kirjota:nickit:time {min tunti paiva kuukausi vuosi} {
 global kirjota
 if {[info exists kirjota(unixtime)]} {
  set uc [unixtime]; set uo $kirjota(unixtime)
  if {[expr ($uc - $uo)/60] >= "$kirjota(update)"} { kirjota:tiedosto; return 1 }
 } else {
  kirjota:tiedosto 
  set kirjota(unixtime) [unixtime]
 }
}
proc kirjota:tiedosto {} {
 global kirjota
 if {![botonchan $kirjota(kannu)]} { putlog "Virhe en ole kanavalla josta vosin kirjoittaa nicklistin"; return 0 }
 set list [chanlist $kirjota(kannu)]
 set chan $kirjota(kannu)
 set o ""; set v ""; set r ""
 foreach i $list {  
  if {$kirjota(quakenetservice) == 0 && [string length $i] == 1} { continue }
  if {$kirjota(botnick) == 0 && [isbotnick $i]} { continue }  
  if {[string length $kirjota(ignore)] >= 1} {
   foreach k $kirjota(ignore) {
    set s [string tolower $i]
    set k [string tolower $k]
    if {$i == "$k"} { set ignore 1 } 
   }
  }
  if {[info exists ignore]} { unset ignore; continue }
  set nick $i
  if {$kirjota(prefix) == 1} {
   if {[isop $nick $chan]} { 
    set tofile "@$nick"; set cp "op"
   } elseif {[isvoice $nick $chan]} {
    set tofile "+$nick"; set cp "vo"
   } else {
    set tofile "$nick"; set cp "rg"
   }
  } else {
   set tofile "$nick"
  }
  if {$kirjota(hostii) == 1} {
   set mask [getchanhost $nick]
   lappend tofile $mask
  }
  if {$kirjota(sortataaxxxxxxxx) == 1} {
   if {$cp == "op"} { lappend o $tofile } elseif {$cp == "vo"} { lappend v $tofile } else { lappend r "$tofile" }
  }
 }
 set all "$o $v $r"
 set file [open $kirjota(tiedosto) w]
 foreach i $all {
  puts $file $i
 }
 if {$kirjota(ppvm) || $kirjota(time)} {
  if {$kirjota(ppvm) == 1} {
   set tof "[clock format [unixtime] -format "%d/%m/%y"] [time]"
  }
  if {$kirjota(time) == 1} {
   lappend tof [time]
  }
  puts $file "\n$tof"
 }
 close $file
 return 0
}

putlog "LADATTU kirjotanickit.tcl v1.0"
