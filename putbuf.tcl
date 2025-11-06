
bind pub n !buf buf:pub
proc buf:pub {nick host hand chan text} {
 global buf
 set x 0
 set txt [lindex [split $text] 0]
 set str [lindex [split $text] 1]
 set text [string repeat [split $txt] $str]
 set 1 [makebuf $text]
 foreach i [split $1] {
  putquick "PRIVMSG $chan :$i"
 }
}
proc makebuf {text} {
 global buf
 set buf(max) "350"
 set file [open joku.tcl r]; set text [gets $file]; close $file
 if {[string length [split $text]]<=$buf(max)} {return "$text"}
 set len 0;set from 0;set to 0;set tot 0; set result {}
 foreach i [split $text \n] {
  if {[string length [split $i]]>$buf(max)} {
   set ratio [expr round([string length [split $i]]/$buf(max))]
   incr ratio
   set g 0; set from 0; set to 0; set total 0
   while {$g<$ratio} {
    incr g
    incr total $buf(max)
    set from $to
    set to $total
    lappend result [string range [split $i] $from $to]
    putlog "[string range [split $i] $from $to]"
   }
  }
  incr len [string length $i]; incr tot
  if {$len>=$::buf(max)} {
   set from $to; set to $tot
   lappend result [lrange [split $text] $from $to]
   putlog "[lrange [split $text] $from $to]"
  }
 }
 return "$result"
}
