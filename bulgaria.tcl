set tj(tiedosto) {db/db.tj.db}
set tj(ikanavat) "#do2,#sme05l"
set tj(onboot) {0}

bind pub - !lis‰‰tj pub:lisaatj
bind pub - !poistatj pub:poistatj
bind pub - !tj pubtj
bind time - "*" tj:time


proc tj:refdb {} {
 global tj
 if {![file exists $tj(tiedosto)]} {return 0}
 set file [open $tj(tiedosto) r]; set data [read -nonewline $file]; close $file
 set novalid "[expr [unixtime]-216000]"
 set muutoksia 0
 set file2 [open $tj(tiedosto).new w]
 set x 0; set z 0; set c 0
 foreach i [split $data \n] {
  incr c
  set pvm [clock scan [lindex [lindex [split $i |] 1] 0]]
  if {$pvm<=$novalid} {incr x; continue} {incr z; puts $file2 "$z [lrange [split $i] 1 end]"; continue}
 }
 close $file2
 file delete $tj(tiedosto)
 file rename $tj(tiedosto).new $tj(tiedosto)
 return "th:refdb suoritettu, tilastoja: poistettiin  : $x/$c, s‰ilytettiin : $z/$c, k‰ytiin l‰pi : $c"
}
proc tj:time {min hour day week year} {
 global tj
 if {$min=="00"||$min=="30"} {set file [open $tj(tiedosto) r]; set tj(laskuridata) [read -nonewline $file]; close $file}
 if {$min=="00"&&([lsearch "00 05 10 15 20" $hour]!="-1")} {
  foreach i [split $tj(laskuridata) \n] {
   set pvm [lindex [lindex [split $i |] 1] 0]
   if {$pvm==[lindex [strftime "%Y-%m-%d %H:%M" [unixtime]] 0]} {
    set tjw [lrange [lindex [split $i |] 0] 1 end]
    set tjj [gettj "-duration [lindex [split $i |] 1]"]
    set kello [lindex [lindex [split $i |] 1] end]
    set kannu [lindex [split $i |] 3]
    putmsg $kannu "\\o/ \\o/ \\o/ T‰n‰‰n kello $kello $tjw :: TJ : \002$tjj\002 \\o/ \\o/ \\o/"
    return 0
   }
  }
 }
}
proc pubtj {nick host hand chan text} {
 global tj
 if {[lsearch "ref refresh update p‰ivit‰ korjaa fixaa fix" [strlwr $text]]!="-1"} {putmsg $chan "p‰ivitet‰‰ tiedot.."; putmsg $chan [tj:refdb]; return 1} 
 if {![string is digit $text]} {putmsg $chan "ei en‰‰ kirjaimii, vaa numeroit gay"; return 0}
 if {$text==""} {
  if {![file exists $tj(tiedosto)]} {putmsg $chan "eioo tiedostoo, et mit‰ mielt oot Einstein, onko niit laskureit k‰ynnis?"; return 0}
  set file [open $tj(tiedosto) r]; set data [read -nonewline $file]; close $file
  set teejiit {}
  set kpl 0
  foreach i [split $data \n] {
	set kannu [lindex [split $i |] 3]
	if {$kannu == $chan} {
		incr kpl
		lappend teejiit "[lindex [split $i |] 0] ([lindex [split $i |] 2])"
	} else { continue }
  }
  putmsg $chan ":: Laskureita : $kpl :: \[ $teejiit ] ::"
  return 0
 } else {
  if {![file exists $tj(tiedosto)]} {putmsg $chan "eioo tiedostoo, et mit‰ mielt oot Einstein, onko toi laskuri k‰ynnis?"; return 0}
  set teejiix $text
  set file [open $tj(tiedosto) r]; set data [read -nonewline $file]
  close $file
  set nyt "[strftime "%Y-%M-%d %H:%M" [unixtime]]"
  foreach i [split $data \n] {
   set sit [lindex [lindex [split $i |] 0] 0]
   if {$sit==$text} {
    set pvm [lindex [split $i |] 1]
    set tjw [lrange [lindex [split $i |] 0] 1 end]
    set tjj [gettj "-duration $pvm"]
    set tjp [gettj "-days $pvm"]
    set pvm [gettj "-pvm $pvm"]
    putmsg $chan ": ($pvm) : $tjw :: TJ : $tjj ($tjp\p‰iv‰‰)"
    return 0
   }
  }
  putmsg $chan "en laske tommottiis, mikset lis‰‰ gay? -> !lis‰‰tj $text|<pvm>"
  return 0
 }
}
proc gettj {text} {
 set param [lindex $text 0]
 set text [lrange $text 1 end]
 set vuosi [lindex [split $text -] 0]
 if {$vuosi>2037} {return 0}
 set sekunnit [expr [clock scan "$text"] - [unixtime]]
 if {$param=="-duration"} {
  set ago [string map {seconds "s " second "s " minutes "m " minute "m " hours "t " hour "t " days "pv " day "pv " weeks "vko " years "v " year "vko " week "vko " " " ""} [duration $sekunnit]]
  set ago [string trimright $ago " "]
  return $ago
 } elseif {$param=="-days"} {
  set ago [expr round($sekunnit/60.0/60.0/24.0)]
  return $ago
 } elseif {$param=="-pvm"} {
  foreach {year month day time} "[split [lindex $text 0] -] [lindex $text end]" {}
  return "$day/$month/$year, $time"
 }
}

proc pub:lisaatj {nick host hand chan text} {
 if {![isop $nick $chan]&&![iso $nick $chan]} {putmsg $chan "$nick: hoida eka itelles v‰h‰ @"; return 0}
 global tj
 if {$text==""} {
	putmsg $chan "K‰yttˆ: !lis‰‰tj <tapahtuman nimi>|<pvm muodossa vvvv kk pp hh mm>|!komento"
	putmsg $chan "K‰yttˆ: !lis‰‰tj Alik Vertin tohtorin v‰itˆstilaisuus|2035 04 28 11 00|!alikverti"
	return 0
 }
 if {[file exists $tj(tiedosto)]} {
  set file [open $tj(tiedosto) r]; set data [read -nonewline $file]
  close $file
 } else {set data "...§..."}
 set teejii [lindex [split $text |] 0]
 set g 0
 foreach i [split $data \n] {
  if {$i!=""} {incr g}
  set index [lrange [lindex [split $i |] 0] 1 end]
  if {[string match -nocase $index $teejii]} {
   putmsg $chan "Hmm. lasken jo tota TJ :t‰, venaa et se loppuu ja lis‰‰ sit GAY"
   return 0
  }
 }
 set pvm [lindex [split $text |] 1]
 if {![string match -nocase "???? ?? ?? ?? ??" $pvm]} {
  putmsg $chan "pvm muodossa: vvvv kk pp hh mm (esim '2006 12 24 18 46')"
  return 0
 } else {
  set raw [lindex [split $text |] 1]
  set komento [lindex [split $text |] 2]
  set kanava $chan
  if {![string match -nocase "!*" $komento]||$komento==""} {putmsg $chan "Komennon tulee alkaa huutomerkill‰, esim !tapahtuma"; return 0}
  if {[string length $komento]>10} {putmsg $chan "Komenton on turhan pitk‰ (yli 10 merkki‰)"; return 0}
  if {[lindex [split $raw] 0]>2037} { putmsg $chan "Tietokoneet ei osaa laskee unixtimee suuremmast pvm ku: 31/12/2038, soz!"; return 0}
  set pvm "[lindex [split $raw] 0]-[lindex [split $raw] 1]-[lindex [split $raw] 2] [join [lrange [split $raw] 3 end] :]"
  set file [open $tj(tiedosto) a]
  puts $file "[incr g] $teejii\|$pvm\|$komento|$kanava"
  close $file
  putmsg $chan ":: Tj ($teejii @ $pvm) lis‰tty, TJ: [gettj "-duration $pvm"], $komento ::"
  tj:addbind "$komento" "$g" "$kanava"
 }
}

proc pub:poistatj {nick host hand chan text} {
 if {$text==""} {putmsg $chan "ime v‰h‰ lekaa, OK?"; return 0}
 if {![isop $nick $chan]&&![iso $nick $chan]} {putmsg $chan "$nick: hoida eka itelles v‰h‰ @"; return 0}
 global tj
 if {[file exists $tj(tiedosto)]} {
  set file [open $tj(tiedosto) r]; set data [read -nonewline $file]
  close $file
 } else {putmsg $chan "hey Eine, eioo filuu, miten voin poistaa gay?"; return 0}
 set file2 [open $tj(tiedosto).new w]
 set g {}
 set k 0
 foreach i [split $data \n] {
  incr k
  set numero [lindex [lindex [split $i |] 0] 0]
  set komento [lindex [split $i |] 2]
  if {$text!="$numero"} {puts $file2 "$k [lrange [split $i] 1 end]"; continue} {set g $i; continue}
 }
 close $file2 
 file delete $tj(tiedosto)
 file rename $tj(tiedosto).new $tj(tiedosto)
 if {$g!=""} {
  putmsg $chan "ok, poistin ton TJ :n, sit‰ oli j‰ljel [gettj "-duration [lindex [split $g |] 1]"]"
  tj:delbind $komento $text $chan
  tj:refdb
  return 0
 } else {
  putmsg $chan "En ees laske tollasii TJ-juttui, nii miten voisin muka poistaa?"
  return 0
 }
}

proc tj:addbind {komento bind chan} {
	bind pub - $komento "pubtj boubbin boubbin@kahvi.eu.org boubbin $chan $bind ;#"
	return 0
}
proc tj:delbind {komento bind chan} {
	unbind pub - $komento "pubtj boubbin boubbin@kahvi.eu.org boubbin $chan $bind ;#"
	return 0
}
proc tj:refbinds {} {
	global tj
	set x 0;
	set file [open $tj(tiedosto) r]; set data [read -nonewline $file]; close $file
	foreach i [split $data \n] {
		incr x
		set komento [lindex [split $i |] 2]
		set kanava [lindex [split $i |] 3]
		if {$komento == ""} { continue }
		tj:addbind $komento $x $kanava
	}
}
if {!$tj(onboot)} {
	global tj
        tj:refbinds
        set tj(onboot) 1
}
