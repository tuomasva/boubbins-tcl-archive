set makedb(file) {db/lyhenteet.db}

proc makedb {} {
 global makedb
 if {![info exists makedb(data)]} {
  set file [open $makedb(file) r]
  set makedb(data) [read -nonewline $file]
  close $file
  putlog "db is now loaded"
 } else {putlog "db already in memory"}
 set file [open "scripts/lyhenteet.db.fixed" w]
 set x 0
 set buffer 0
 foreach i [split $makedb(data) \n] {
  if {[string match "<h2>*" $i]} {
   if {[info exist line]} {puts $file $line; unset line}
   regsub -all -- {<.*?>} $i "" otsake
   putlog "we have an otsake -> '$otsake"
   if {[string length $otsake]<=2} {
    puts $file ""
    puts $file "$otsake"
    continue
   } else {putlog "otsake was faik, can't be... you fucked up somehwre"; continue}
  } elseif {[string match "*BR><STRONG>*" $i]} {
   if {[info exists line]} {puts $file "$line"}
   set line "[string map {<p> "" </p> "" <BR> "" <br> "" <EM> "" <em> "" </EM> "" </em> "" <STRONG> "" <strong> "" &ouml; ö &auml; ä &Ouml; Ö &Auml; Ä} $i]"
   regsub -all -- { </STRONG>} $line "|" line
   continue
  } else {append line [string map {<p> "" </p> "" <BR> "" <br> "" <EM> "" <em> "" </EM> "" </em> "" <STRONG> "" <strong> "" &ouml; ö &auml; ä &Ouml; Ö &Auml; Ä} $i]}
 }
 close $file
 putlog "file o kii"
}
