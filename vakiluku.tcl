set vluku(db) 0
set vluku(db.) "db/db.vakiluku.db"

bind pub - !vluku pub:vluku
bind pub - !väkiluku pub:vluku

proc pub:vluku {nick host hand chan text} {
 global vluku
 if {!$vluku(db)} {dbload:vluku}
 if {[strlwr $text]=="playboy mansion"} { 
  putmsg $chan ":: [ekaisol playboymansion] : Väestö 69, joista miehiä 1 ($nick), naisia 68 : Sijoitus koon mukaan 715517 :"
  return 0
 }
 set haku [strlwr [lindex [split $text] 0]]
 if {$haku==""} {set kutsu "yh"; set haku "yht"}
 if {[string is digit $haku]&&($haku!="yht")} {set kutsu "jn"}
 if {[string is alpha $haku]&&($haku!="yht")} {set kutsu "nm"}
 if {[strlwr $haku]=="pienin"} {set kutsu "pn"}
 if {[strlwr $haku]=="suurin"} {set kutsu "sr"}
 if {$haku=="top10"} {
  if {[lindex [split $text] 1]==""} {set kutsu "top10"}
  if {[lindex [split $text] 1]=="miehet"} {set kutsu "top10m"}
  if {[lindex [split $text] 1]=="naiset"} {set kutsu "top10n"}
  if {[lindex [split $text] 1]==""} {set kutsu "top10"}
 }

 set rivi [get:vakiluku "-$kutsu" "$haku"]
 if {$rivi=="-0"} {putmsg $chan "$nick: kuntaa ei löytynyt järjestysnumerolla ($haku)"; return 0}
 if {$rivi=="-1"} {putmsg $chan "$nick: kuntaa ei löytynyt nimellä ($haku)"; return 0}
 if {$rivi=="-2"} {putmsg $chan "$nick: kuntaa ei löytynyt ehdoilla pienin"; return 0}
 if {$rivi=="-3"} {putmsg $chan "$nick: kuntaa ei löytynyt ehdoilla suurin"; return 0}

 if {$kutsu=="jn"} {
  set paikkakunta [lindex [split $rivi ,] end]
  set jarjestysnu $haku
 } elseif {$kutsu=="nm"} {
  set jarjestysnu [lindex [split $rivi ,] end]
  set paikkakunta $haku
 }
 if {$kutsu!="yh"} {
  set vaesto [tuhaterotin [lindex [split $rivi ,] 0]]
  set miehet [tuhaterotin [lindex [split $rivi ,] 1]]
  set naiset [tuhaterotin [lindex [split $rivi ,] 2]]
  set rivi2 ":: [ekaisol $paikkakunta] : Väestö $vaesto, joista miehiä $miehet, naisia $naiset : Sijoitus koon mukaan $jarjestysnu :"
 } else {
  set vaesto [tuhaterotin [lindex [split $rivi ,] 2]]
  set miehet [tuhaterotin [lindex [split $rivi ,] 0]]
  set naiset [tuhaterotin [lindex [split $rivi ,] 1]]
  set rivi2 ":: Suomi - Finland : Väestö : Väestö $vaesto, joista miehiä $miehet, naisia $naiset :"
 }
 putmsg $chan "$rivi2"
 return 1
}
proc dbload:vluku {} {
 global vluku vluvut vluvut1 vluvut2
 array unset vluvut
 set file [open $vluku(db.) r]
 set data [strlwr [read -nonewline $file]]
 close $file
 foreach {i1 i2 i3 i4 i5 i6 i7 i8 i9 i10 i11 i12} [split $data \n] {
  if {[string match -nocase {*koko maa yhteensä*} $i1]} {set vluvut(yht) "[string map {" " ""} $i3,$i5,$i7]"}
  set vluvut1([join $i2]) "[string map {" " ""} [join $i11,$i7,$i9]],[lindex [join $i5] 0]"
  set i5 [string map {ä aaaoo ö oooaa} $i5]
  set vluvut2([lindex [join $i5] 0]) "[string map {" " ""} [join $i11,$i7,$i9,$i2]]"
  set vluvut(viimeinen) "[join $i2]"
 }
 set vluku(db) 1
 return 1
}
proc get:vakiluku {kutsu haku} {
 global vluku vluvut vluvut1 vluvut2
 set rd {}
 putlog $kutsu
 if {$kutsu=="-jn"} {
  if {[info exists vluvut1($haku)]} {return "$vluvut1($haku)"} {return "-0"}
 } elseif {$kutsu=="-nm"} {
  regsub -all -- {ä} $haku "aaaoo" haku
  regsub -all -- {ö} $haku "oooaa" haku
  if {[info exists vluvut2($haku)]} {return "$vluvut2($haku)"} {return "-1"}
 } elseif {$kutsu=="-pn"} {
  if {[info exists vluvut(viimeinen)]} {return "$vluvut($vluvut(viimeinen))"} {return "-2"}
 } elseif {$kutsu=="-sr"} {
  if {[info exists vluvut1(1)]} {return "$vluvut1(1)"} {return "-3"}
 } elseif {$kutsu=="-top10"} {
  putmsg $chan "kesken."; return 1
 } elseif {$kutsu=="-yh"} {
  if {[info exists vluvut(yht)]} {return $vluvut(yht)} {"return -4"}
 }
}
proc tuhaterotin {luku} {
 set luku [string map {, "" . "" - "" ^ "" + "" - "" * ""} $luku]
 if {[string length $luku]<=3} {return $luku}
 set tmp {}; set tmp2 {}; set k 0
 foreach i [split $luku {}] {
  if {$tmp==""} {set tmp $i; continue}
  set tmp "$i$tmp" 
 }
 foreach i [split $tmp {}] {
  incr k; if {$k==3} {set k 0; set tmp2 " $i$tmp2"} {set tmp2 $i$tmp2}
 }
 return "$tmp2"
}
proc ekaisol {text} {
 if {[llength $text] > 1} {
  foreach i $text {
   lappend ntext "[string toupper [string index $i 0]][strlwr [string trimleft $i [string index $i 0]]]"
  }
 } else {
  set ntext "[string toupper [string index $text 0]][strlwr [string trimleft $text [string index $text 0]]]"
 }
 return "$ntext"
}

