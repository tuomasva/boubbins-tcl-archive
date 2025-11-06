bind pub - !lamenick lame:pub
proc lame:pub {nick host hand chan text} {

 if {$text!=""} {set nick [lindex [split $text] 0]}
 set nickinpituus [string length $nick]
 set isot 0
 set pien 0
 set merk 0
 set nume 0
 set score 0
 incr score $nickinpituus
 set vok [expr [getalpha "kon" "$nick"] * 3]
 set kon [expr [getalpha "vok" "$nick"] * 3]
 set ratio [expr $vok-$kon]
 if {$ratio<0} {set ratio [expr $ratio - ($ratio + $ratio)]}
 incr score $ratio
 if {[string is upper $nick]} {incr score [expr round(pow($nickinpituus,$nickinpituus))]}
 foreach i [split $nick {}] {
  if {[string is alpha $i]} {
   if {[info exists alpha($i)]} {incr alpha($i)} {set alpha($i) 1}
   if {[string is upper $i]} {incr isot} {incr pien}
  } elseif {[string is integer $i]} {incr nume} {incr merk}
 }
 if {$isot>$pien} {incr score [expr round(pow($isot,$isot)-pow($pien,$pien))]}
 if {$merk} {incr score [expr round(pow(8.$merk,4.2345))]}
 if {$nume} {incr score [expr round(pow(5.$nume,3.2345))]}
 foreach i [array names alpha] {
  if {$alpha($i)==7} {incr score [expr round(pow($nickinpituus-7,7)/2)]}
  if {$alpha($i)==6} {incr score [expr round(pow($nickinpituus-6,6)/2)]}
  if {$alpha($i)==5} {incr score [expr round(pow($nickinpituus-5,5)/3)]}
  if {$alpha($i)==4} {incr score [expr round(pow($nickinpituus-4,4)/3)]}
  if {$alpha($i)==3} {incr score [expr round(pow($nickinpituus-3,3)/4)]}  
 }
 if {$nickinpituus==10} {incr score [expr $score + 350]}
 if {$nickinpituus>=12} {incr score [expr round(pow($score,2))]}
 if {$merk>=[expr $isot+$pien]} {incr score [expr round(pow($merk,$merk))]}
 if {$nume>=2} {incr score [expr round(pow($nume,$nume))]}
 
 set len [expr [string length $score]]
 set tim [expr $len/2]
 set calc [string repeat "/$len" $tim]
 set score [expr $score$calc]

 putmsg $chan "$nick => Pisteet $score"
}
proc getalpha {type text} {
 if {$type!="vok"&&$type!="kon"} {return "no such type, must be on of: vok, kon"}
 set tmp aeiouyäö; set kon 0; set vok 0
 foreach i [split $text {}] {
  if {[string is alpha $i]} {
   if {[string match -nocase "*$i*" $tmp]} {incr vok} {incr kon}
  }
 }
 if {$type=="kon"} {return $kon} {return $vok}
} 


