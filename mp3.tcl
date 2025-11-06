set mp3(kanavat) "#do2,#suomi"

bind pub - !mp3 mp3:np1
bind time - * mp3:time
proc mp3:time {min hour day month year} {
 if {[rand 9000]==4} {
  mp3:np
 }
}
proc mp3:np1 {n h ha c t} {mp3:np}
proc mp3:np {} {
 set file [open db/mp3.txt r]; set data [read -nonewline $file]
 close $file
 set rivit [llength [split $data \n]]
 putmsg $::mp3(kanavat) "np: [lrange [lindex [split $data \n] [rand $rivit]] 1 end]"
}
