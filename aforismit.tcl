bind pub - !aforismi aforismit_pub
proc aforismit_pub {nick host hand chan text} {
 global peipe
 set file [open db/aforismit.txt r]
 set data [read -nonewline $file]
 close $file
 set max [expr [llength [split $data \n]] + 1]
 set aforismi [lindex [split $data \n] [rand $max]]
 putmsg $chan "[join $aforismi]"
}
