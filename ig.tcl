bind pub - !ig pub:ig
proc pub:ig {nick host hand chan text} {
 set text [lindex [split $text] 0]
 if {$text!=""} {putmsg $chan "http://irc-galleria.net/view.php?nick=$text"}
 return 0
}
