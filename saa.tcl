# ---

package require http

set saa(kanavat) {}

set saa(tiedosto) {db/mittauskohteet.db}

set saa(mtc) {<TD WIDTH=260><FONT FACE="Helvetica, Arial" SIZE=2>???*</FONT></TD>}
set saa(url) {http://alk.tiehallinto.fi/alk/tiesaa/tiesaa_maak_}
set saa(ext) {.html}

bind pub - !sää saa:proc
bind pub - !saa saa:proc

# ---

proc saa:proc {nick host hand chan text} {
 global saa
 if {[saa:chancheck $chan]} {
  if {$text==""} {set nfo [saa:kohdekpl]; putmsg $chan ": Seurataan ([lindex $nfo 0]) maakuntaa, mittauspisteitä yhteensä ([lindex $nfo end]) kpl :"; return 0}
  if {$text=="paperstreet"||$text=="paperstreet soap company"} {
   putmsg $chan "Kohde (Paperstreet, Soap Co.) : Mitattu [time] \[!] Ilmanlämpötila : (2[rand 10].2°C) \[!] Tienlämpötila : (26.1°C) \[!] Muut tiedot : Pouta, kuiva. Paljon spacemonkey -nimisiä henkilöitä alueella."
   return 0
  } elseif {$text=="lande"||$text=="maaseutu"||$text=="downin koti"} {
   putmsg $chan "Kohde (Lande, Pönde) : Mitattu [time] \[!] Ilmanlämpötila : (1.2°C) \[!] Tienlämpötila : (3.1°C) \[!] Muut tiedot : Tylsä mesta."
   return 0
  }
  # putmsg $chan "olen Tilasto, olen yököttävä, en osaa kertoa enää säätietoja.."; return 0
  set validkohde [ismittauskohde $text]
  if {$validkohde} {
   set url $saa(url)
   append url $validkohde
   append url $saa(ext)
   set token [http::config -useragent Mozilla]
   set token [http::geturl $url -timeout 4000]
   upvar #0 $token state
   if {$state(status)=="timeout"} {
    putlog "Saa.tcl : sivusto ei vastaa.. (4s)"
    putmsg $chan "Sivusto ei vastaa (4s), yritä uudelleen."
    return 0
   }
   set trlooking 0
   set kohdenum 0
   foreach i [split $state(body) \n] {
    if {[string match -nocase "*<B>Päivitetty:</B>*" $i]} {regsub -all -- {\<(.*?)>} $i "" updated; set updated [lrange [split $updated] 1 end]}
    if {[string match -nocase $saa(mtc) $i]} {
     regsub -all -- {\<(.*?)>} $i "" string
     set mahdkohd "[string map {, ""} [lindex [split $string] 2]]"
     set mahdkohd1 "[string map {, ""} [lindex [split $string] 3]]"
     regsub -all -- {ä} $mahdkohd "AAAA" mahdkohd
     regsub -all -- {ö} $mahdkohd "OOOO" mahdkohd
     regsub -all -- {ä} $text "AAAA" text
     regsub -all -- {ö} $text "OOOO" text
     if {[lsearch [strlwr $mahdkohd] [strlwr $text]]>=0||[lsearch [strlwr $mahdkohd1] [strlwr $text]]>=0} {
      incr kohdenum
      set trlooking 1
      set saa(tiedot${kohdenum}-kohde) [lrange [split $string ;] 2 end]
      continue
     }
    } elseif {$trlooking&&$i!="</TR>"} {
     regsub -all -- {\<(.*?)>} $i "" i
     incr trlooking
     if {$trlooking=="2"} { set saa(tiedot${kohdenum}-mitattu) "$i"; continue}
     if {$trlooking=="3"} { set saa(tiedot${kohdenum}-ilmac) "[string map {" " ""} $i]"; continue}
     if {$trlooking=="4"} { set saa(tiedot${kohdenum}-tiec) "[string map {" " ""} $i]"; continue}
     if {$trlooking=="5"} { set saa(tiedot${kohdenum}-sade) "$i"; continue}
     if {$trlooking=="6"} { set saa(tiedot${kohdenum}-keli) "$i"; set trlooking 0; continue}
    } else {continue}
   }
   http::cleanup $token
   set i 0
   while {$i<$kohdenum} {
    incr i
    if {$saa(tiedot${i}-ilmac)=="&nbsp\;"} { set saa(tiedot${i}-ilmac) "ei tietoa"} {append saa(tiedot${i}-ilmac) "°C"}
    if {$saa(tiedot${i}-tiec)=="&nbsp\;"} { set saa(tiedot${i}-tiec) "ei tietoa"} {append saa(tiedot${i}-tiec) "°C"}
    if {$saa(tiedot${i}-sade)=="&nbsp\;" && $saa(tiedot${i}-keli)=="&nbsp\;"} { set keli "0"}
    if {$saa(tiedot${i}-sade)=="&nbsp\;" && $saa(tiedot${i}-keli)!="&nbsp\;"} { set keli "$saa(tiedot${i}-keli)"}
    if {$saa(tiedot${i}-sade)!="&nbsp\;" && $saa(tiedot${i}-keli)=="&nbsp\;"} { set keli "$saa(tiedot${i}-sade)"}
    if {$saa(tiedot${i}-sade)!="&nbsp\;" && $saa(tiedot${i}-keli)!="&nbsp\;"} { set keli "$saa(tiedot${i}-sade), [strlwr $saa(tiedot${i}-keli)]"}
    if {![info exists saa(tiedot${i}-kohde)]} {putmsg $chan "tietoja ei saatu."; break}
    if {$keli==0} {
     set line "Kohde ($saa(tiedot${i}-kohde)) : Mitattu $saa(tiedot${i}-mitattu) \[!] Ilmanlämpötila : ($saa(tiedot${i}-ilmac)) \[!] Tienlämpötila : ($saa(tiedot${i}-tiec)) \[!] Päivitys : $updated"
    } else {
     set line "Kohde ($saa(tiedot${i}-kohde)) : Mitattu $saa(tiedot${i}-mitattu) \[!] Ilmanlämpötila : ($saa(tiedot${i}-ilmac)) \[!] Tienlämpötila : ($saa(tiedot${i}-tiec)) \[!] Keli : $keli \[!] Päivitys : $updated"
    }
    array unset saa(tiedot${i}-kohde) 
    array unset saa(tiedot${i}-mitattu)
    array unset saa(tiedot${i}-ilmac)
    array unset saa(tiedot${i}-tiec)
    if {$i>2} {putmsg $nick $line} {putmsg $chan $line}
   }
  } else { putnotc $nick "kohdetta ei mitata."; return 0 }
 } else { return 0}
 return 0
}

# ---

proc ismittauskohde {kohde} {
 global saa saadb
 if {![info exists saa(db-ready)]} {
  if {![saa:load:db]} {
   putlog "error while loading saa database.."
   return 0
  }
 }
 regsub -all -- {ä} $kohde "AAAA" kohde
 regsub -all -- {ö} $kohde "OOOO" kohde
 set tmp {1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19}
 foreach i $tmp {
  if {[lsearch [strlwr $saadb($i)] [strlwr $kohde]]>=0} {return $i} else {continue}
 }
 return 0
}

# ---

proc saa:load:db {} {
 global saa saadb
 putlog "Saa.tcl : ladataan database..."
 set file [open $saa(tiedosto) r]
 set raw [read -nonewline $file]
 close $file
 set k 0
 foreach i [split $raw \n] {
  set pk [join [lindex [split $i :] 1]]
  incr k
  set pk [string map -nocase {ä AAAA ö OOOO} $pk]
  set saadb($k) "$pk"
  putlog "`--- database($k), [llength $pk] kohdetta ladattu."
 }
 set saa(db-ready) 1
 putlog "Saa.tcl : databaset valmiina ($k) kpl"
 return 1
} 

# ---


proc saa:chancheck {chan} {
 global saa
 if {$saa(kanavat)==""} {return 1}
 foreach i $saa(kanavat) {
  if {[string compare -nocase $i $chan]==0} {return 1}
 } 
 return 0
}

proc saa:kohdekpl {} {
	global saa
	set file [open $saa(tiedosto) r]
	set raw [read -nonewline $file]
	close $file
	set maakunnat 0
	set kohteet 0
	foreach i [split $raw \n] {
		incr maakunnat
		set rivi [lrange [split $i :] 1 end]
		set kpl [llength [split $rivi]]
		set kohteet [expr $kohteet+$kpl]

	}
	return "$maakunnat $kohteet"
}

# ---
