set lisaa(triggeri) "!lisääkaikki"

set lisaa(oikeudet) "m|m"

set lisaa(autoXskip) "1"

set lisaa(skipnick) ""

set lisaa(ainaf) "1"

set lisaa(ainafreg) "0"

set lisaa(lisaareg) "1"

set lisaa(pienikannu) "10"

set lisaa(alennetaanko) "0"


###

bind pub $::lisaa(oikeudet) $::lisaa(triggeri) lisaakaikki:pub
proc lisaakaikki:pub {nick host hand chan text} {
 global lisaa
 if {[llength [chanlist $chan]] <= "$::lisaa(pienikannu)"} {
  putnotc $nick "Tuo kanava on niin pieni, että pystyt lisäämään käyttäjät käsinkin."
  return 0
 }
 set flag ""
 set text [string tolower $text]
 if {$lisaa(ainaf)} { append flag f }
 foreach i [chanlist $chan] {
  if {[string length $i] == 1 || [isbotnick $i]} { putmsg $chan "skipXnick tai Botnick -- jatketaan"; continue }
  if {[llength $lisaa(skipnick)]} {
   set d [string tolower $lisaa(skipnick)]
   set r [string tolower $i]
   if {[lsearch -exact "$d" "$r"] != "-1"} { putmsg $chan "skipnick -- jatketaan"; continue }
  }
  if {[validuser $i]} {
   set tmp [lindex "[split [chattr [nick2hand $i] $chan] |]" 1]
   if {$tmp != "-"} {
    if {[string length $flag]} {
     if {[string match "*m*" $tmp]} {
      chattr [nick2hand $i] |f $chan
      continue
     } elseif {[string match "*o*" $tmp]} {
      if {[isop $i $chan]} {
       chattr [nick2hand $i] |f $chan
       continue
      } elseif {[isvoice $i $chan]} {
       if {$lisaa(alennetaanko)} {
        chattr [nick2hand $i] |-ol+v$flag $chan
       } else {
        chattr [nick2hand $i] |f $chan
        continue
       }
      } else {
       if {$lisaa(alennetaanko)} {
        if {$lisaa(ainafreg)} {
         chattr [nick2hand $i] |-olv+f $chan
        } else {
         chattr [nick2hand $i] |-$tmp $chan
         chattr [nick2hand $i] |f $chan
        }
       } else {
        chattr [nick2hand $i] |f $chan
        continue 
       }
      }
     } elseif {[string match "*v*" $tmp]} {
      if {[isop $i $chan]} {
       chattr [nick2hand $i] |o$flag $chan
      } elseif {[isvoice $i $chan]} {
       if {$lisaa(ainaf)} {
        chattr [nick2hand $i] |f $chan
       } else { continue }
      } else {
       if {$lisaa(alennetaanko)} {
        if {$lisaa(ainafreg)} {
         chattr [nick2hand $i] |-v+f $chan
        } else {
         chattr [nick2hand $i] |-v $chan
        }
       } else { 
        continue
       }
      }
     } else {
      if {[isop $i $chan]} {
       if {$lisaa(ainaf)} {
        chattr [nick2hand $i] |f $chan
       } else { chattr [nick2hand $i] |-f $chan }
       chattr [nick2hand $i] |ov $chan
      } elseif {[isvoice $i $chan]} {
       if {$lisaa(ainaf)} {
        chattr [nick2hand $i] |f $chan
       }
       chattr [nick2hand $i] |v $chan
      } elseif {$lisaa(ainafreg)} {
       chattr [nick2hand $i] |f $chan
      } else { chattr [nick2hand $i] |-f $chan }
     }
    }
   } else {
    if {$lisaa(ainaf)} {
     chattr [nick2hand $i] |f $chan
    }
    if {[isop $i $chan]} {
     chattr [nick2hand $i] |ov $chan
    } elseif {[isvoice $i $chan]} {
     chattr [nick2hand $i] |v $chan
    } else {
     if {!$lisaa(ainafreg)} {
      chattr [nick2hand $i] |-f $chan
     } 
    }
   }
  } else {
   if {[string length $i] > 9} {
    set handt [string range $i 0 9]
   } else {
    set handt "$i"
   }
   set j ""
   if {$lisaa(ainaf)} { set j "f" }
   if {[isop $i $chan]} {
    adduser $i [maskhost [getchanhost $i]]
    chattr $handt |ov$j $chan
   } elseif {[isvoice $i $chan]} {
    adduser $i [maskhost [getchanhost $i]]
    chattr $handt |v$j
   } elseif {$lisaa(lisaareg)} {
    adduser $i [maskhost [getchanhost $i]]
    if {$lisaa(ainafreg)} { 
     chattr [nick2hand $i] |f $chan
    }
   } else { continue }
  }
 }
}
proc getprefixes {chan} {
 set ops 0
 set voc 0
 set reg 0
 foreach i [chanlist $chan] {
  if {[isop $i $chan]} {
   incr ops
  } elseif {[isvoice $i $chan]} {
   incr voc
  } else { incr reg }
 }
 return "$ops $voc $reg"
}
