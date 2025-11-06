bind join - "#suomi *" spam:proc
proc spam:proc {nick host hand chan} {
 return 0
 if {[matchattr $hand o|v $chan]} {return 0}
 if {[matchattr $hand f|f $chan]} {return 0}
 if {[matchattr $hand o|o $chan]} {return 0}
 set nik [string map {_ "" - "" [ "" ] "" ` "" ` "" ^ "" | ""} $nick]
 if {[regexp -nocase {^[a-zA-Z]{2,}[0-9]$} $nik]==1} {
  newchanban $chan [maskhost [getchanhost $nick]] $::botnick "100% owned." 0
 }
}
