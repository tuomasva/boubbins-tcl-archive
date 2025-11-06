bind pub - !yhtälö pub:yhtalo

proc pub:yhtalo {nick host hand chan text} {
 if {![string match *x* $text]} {putmsg $chan "Yhtälössä tulee olla vähintään yksi x :n arvo"; return 0}
 if {![string match *=* $text]} {putmsg $chan "Yhtälön tulee olla muotoa 'n=n'"; return 0}
 if {[string match "." $text]} {putmsg $chan "Toistaiseksi ei desimaalilukuja"; return 0}
 set vasen [lindex [split $text =] 0]
 set oikea [lindex [split $text =] end]
 set vasen [yhtalo:teelasku $vasen]
 putlog $vasen
 set oikea [yhtalo:teelasku $oikea]
 set ratkaise [yhtalo:ratkaise "$vasen" "$oikea"]
 switch ratkaise {
  -1 {putmsg $chan "Epäyhtälö"; return 0}
  -2 {putmsg $chan "x=x, 0=0, 'tyhmä-yhtälö'; return 0}
 }
 putmsg $chan "Yhtälön vastaus on \"x = $ratkaise\""
 return 0
}

proc yhtalo:ratkaise {vasen oikea} {
 regsub -all -- {[0-9]{0,}x} $vasen "" veix
 regsub -all -- {[0-9]{0,}x} $oikea "" oeix
 set vas [expr [string map {x ""} $vasen]]
 set oik [expr [string map {x ""} $oikea]]
 if {[string match "*\**" $veix]||[string match "*\**" $oeix]} {
  if {[string match "*\**" $oeix]&&[string match "*\**" $veix]} {
   if {[expr $vas]!=[expr $oik]} {return -1} {return -2}
  } else {
   # toisel puolel kertolasku, eio tietoo kummal, mut eio kummalki
   if {[string match "*\**" $veix]} {
    if {[string match "*/*" $oeix]} {
     if {[expr $vas]!=[expr $oik]} {return -1} {return -2}
    }
   } else {
    if {[string match "*/*" $veix]} {
     if {[expr $vas]!=[expr $oik]} {return -1} {return -2}
    }
   }
  }
 } elseif {[string match "*/*" $veix]||[string match "*/*" $oeix]} {
  if {[string match "*/*" $oeix]&&[string match "*/*" $veix]} {
   if {$vas!=$oik} {return -1} {return -2}
  } else {
   # toisel puolel jakolasku, eio tietoo kummal, mut eio kummalki
   if {[string match "*/*" $veix]} {
    if {[string match "*\**" $oeix]} {
     if {[expr $vas]!=[expr $oik]} {return -1} {return -2}
    }
   } else {
    if {[string match "*\**" $veix]} {
     if {[expr $vas]!=[expr $oik]} {return -1} {return -2}
    }
   }
  }
 }
}

proc yhtalo:testi {nick host hand chan text} {
 if {[string match *=* $text]} {putmsg $chan "$nick: Toistaiseksi vain sieventäminen: kerto,jako,plus ja minus"; return 0}
 if {[string match *^* $text]} {putmsg $chan "$nick: Toistaiseksi vain sieventäminen: kerto,jako,plus ja minus"; return 0}
 if {[string match *)* $text]} {putmsg $chan "$nick: Ei sulkuja toistaiseksi"; return 0}
 set tulos [yhtalo:teelasku $text]
 putmsg $chan "Yhtälö ($text) sieventyi muotoon: $tulos"
 return 1
}
proc yhtalo:teelasku {vasen} {

 if {[llength [split $vasen +-*/]]==1} {return $vasen}

 # 1=kerto | 2=jako | 3=plus | 4=minus #

 set fc(1) [split $vasen /+-]
 set fc(2) [split $vasen *+-]
 set fc(3) [split $vasen */]
 set fc(4) [split $vasen */]
 set fc(x) 0
 set fc(c) .
 set fc(t) {}
 set tmp {}
 set tmp2 {}
 set fc(on) 0
 set fc(*/) $vasen
 set fc(var) {}

 while {$fc(x)<3} {
  incr fc(x)
  switch $fc(x) {1 {set fc(c) {\*}} 2 {set fc(c) /} 3 {set fc(c) +} 4 {set fc(c) -}}
  foreach fc(i) $fc($fc(x)) {
   putlog "\}"
   putlog " "
   putlog "\$fc(t) => $fc(t)"
   putlog " "
   putlog "FOREACH:\002 $fc(i) \002\{"
   if {$fc(var)!=""} {putlog "\002\0032Väliväri o jonos... $fc(var)"}
   if {[string match *$fc(c)* $fc(i)]||($fc(x)==3&&[string match *-* $fc(i)])} { 
    if {[string match *x* $fc(i)]} {
     if {$fc(c)=="+"||$fc(c)=="-"} {

      # poistetaan muuttujasta kaikki Nx-termit, ja lasketaan plus/miinus laskut yhteen
      # jonka jälkeen lisätään Nx-termit takaisin. Ja liitetään fc(t) muuttujaan.

      set tmp2 {}
      if {$fc(on)==0} {
       set fc(on) 1
       foreach {fc(q) fc(w)} [regexp -inline -all {.([0-9]{0,}x)} "$fc(*/)"] {
        if {[string match *x* $fc(q)]} {append tmp2 $fc(q); continue} {continue}
       }
       if {[llength [split $tmp2 x]]<=2} {
        if {$fc(t)==""} {
         append fc(t) $tmp2
        } else {set fc(t) "$tmp2$fc(t)"}
       } else { 
        set tmp2 [string map {x ""} $tmp2]
        set tmp2 [expr $tmp2]
        if {$tmp2} {
         if {$fc(t)==""} {
          append fc(t) $tmp2
         } else {set fc(t) "$tmp2$fc(t)"}
        }
       }
      }
      regsub -all -- {(.)[0-9]{0,}x} $fc(i) "" tmp
      if {$tmp==""} {continue}
      putlog "\$fc(i) :stä jäi '$tmp' X: ien poiston jälkeen, lasketaa pois"
      putlog ">>>[split $tmp $fc(c)]<<<"
      if {([lindex [split $tmp $fc(c)] 0]==""||[lindex [split $tmp $fc(c)] end]=="")&&[llength [split $tmp $fc(c)]]==2} {
       putlog "\002ASETETAAN välivar ($tmp)"
       set fc(var) $tmp
       continue
      } else {
       set fc(var) ""
       putlog "EI OLLUT VÄLIVAR, joten lasketaan :)))"
       set tmp [string trimleft $tmp +]
       set tmp [expr $tmp]
       putlog "laskettu $tmp"
       if {$tmp>0} {append fc(t) "+$tmp"} {append fc(t) $tmp}
       continue
      }
     } else {
      putlog "TOKA-ALIN LASKURI"
      set tmp [string map {x ""} $fc(i)]
      set tmp [expr $tmp]
      append tmp x
      append fc(t) $tmp
      set fc(*/) $tmp
      continue
     }
    } else {
     putlog "ALIN LASKURI"
     set tmp [expr $fc(i)]
     set fc(var) ""
     if {$tmp!=0} {if {$tmp>0} {append fc(t) "+$tmp"} {append fc(t) $tmp} }
     continue
    }
   } else {continue}  
  }
 }
 if {$fc(var)==""} {return $fc(t)} {return $fc(t)$fc(var)}
}

proc 1yhtalo:teelasku {vasen} {
 set laskuraw [split $vasen x]
 set x_arvot {}
 set ll 0
 set slast {}
 foreach i $laskuraw {
  if {$i==""} {set ll 1; break}
  if {[string is digit $i]} {
   append x_arvot $i\x; continue
  } else {
   set advanced [split $i {}]
   set last {}
   foreach o $advanced {
    if {[string is digit $o]} {continue} {set last $o}
   }
   set slast "$last[lindex [split $i +-/*] end]x"
   append last [lindex [split $i +-/*] end]x
   append x_arvot $last
  }
 }
 if {!$ll} {
  set x_arvot [string map "$slast \"\"" $x_arvot]
 }
 putlog "\$vasen @ $vasen"
 putlog "\$x_arvot @ $x_arvot"
 regsub -all -- {(.)[0-9]{0,}x} $vasen "" m-m-l-i-x
}


