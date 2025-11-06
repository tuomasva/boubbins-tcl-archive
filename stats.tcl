bind pub - !statsit pub:statsit
proc pub:statsit {nick host hand chan text} {
 putmsg $chan "Stats @ http://bot.daug.net:1256/[string map {# ""} $chan] (statsmod) ja http://bot.daug.net/~boubbin/stats/[string map {# ""} $chan].html (pisg)"
 return 0
}
