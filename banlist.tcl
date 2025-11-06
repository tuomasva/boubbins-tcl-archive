bind pubm - "#* baninfo*" ban:list
bind pubm - "#* binfo*" ban:list
bind pubm - "#* bans*" ban:list"
bind pubm - "#* banlist*" ban:list

proc ban:list {nick hsot hand chan text} {
 set 1 [lindex [split $text] 0]
 putlog $1
 if {$1!="$::botnick"} {return 0}
 if {[isop $nick $chan]||[iso $nick $chan]} {
  set text [lrange [split $text] 2 end]
  if {$text!=""} {
   putlog $text
   if {[isban $text $chan]} {
    foreach i [banlist $chan] {
     set host [lindex $i 0]
     if {$text==$host} {
      set age [lindex $i 2]
      if {$age!=0} {
       set age "[expr ($age-[unixtime])/60/60/24] päivää"
      } else {
       set age "ikuisesti"
      }
      set setby [lindex $i end]
      set why [lindex $i 1]
      if {$why==""} {set why "ei syytä"}
      break
     }
    }
    putmsg $chan "($host) :: Voimassa $age :: Asettaja $setby :: Syy \"$why\" ::"
   } else {putmsg $chan "Hostia ei löytynyt, kokeile: $::botnick mban <host lause>"}
   return 0
  }
  set aika [clock clicks]
  if {[file exists ~/public_html/banlist/$chan.banlist.txt]} {file delete ~/public_html/banlist/$chan.banlist.txt}
  set file [open ~/public_html/banlist/$chan.banlist.txt w]
  puts $file "> Lista banneista kanavalla $chan < Tehty [clock format [unixtime] -format %d.%m.%Y], $nick"
  puts $file " "
  puts $file " "
  foreach i [banlist $chan] {
   set ban [lindex $i 0]
   set age [lindex $i 2]
   if {$age!=0} {
    set age "[expr ($age-[unixtime])/60/60/24] päivää"
   } else {
    set age "ikuisesti"
   }
   set setby [lindex $i end]
   set why [lindex $i 1]
   puts $file "$ban"
   puts $file " > voimassa $age"
   puts $file " > asettaja $setby"
   if {$why!=""} {
    puts $file " > syy ($why)"
   } else {
    puts $file "ei syytä."
    set why "1234567890"
   }
   puts $file " "
   puts $file "[string repeat "-" [string length $why]]"
   puts $file " " 
  }
  close $file
  set aika2 [clock clicks]
  set tot [string index [expr $aika2 - $aika] 0].[string index [expr $aika2 - $aika] 1]
  putmsg $chan "> http://bot.daug.net/~boubbin/banlist/$chan.banlist.txt < ($tot\sec)"
 }
}
