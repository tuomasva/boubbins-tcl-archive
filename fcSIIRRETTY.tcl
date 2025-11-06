 ###############################
#    Fight Club (fc.tcl) v1.2   #
#   boubbin #tcl.fi @ QuakeNet  #
 ###############################


###
# Info
###
#
# Fetch fighclub movie quotes form a file and msg's them to channel.
# (using final screenplay of fightclub 1328 quotes)
#
#
#
#   Here is how it works:
#
#   random  	 Random quote
#   <number>	 Quote num <number>
#   <*match*>	 anything mathing <*match*>
#
#  
#   Examples
#
#   !fc          	"(Jack) You met me at a very strange time in my life" < 1328
#   !fc 4	 	"(Jack (v.o.)) With a gun barrel between your teeth, you speak only in vowels." < 4
#   !fc *bitch tits*	Found quotes < 12 16
#   !fc *men is*	"(Jack) Yes, we're men. Men is what we are." < 15
#
#
#
#
#
########



###
# Settings
###
#
#
# Set here the channels where the script should work
# (separate by space)
set fc(kanava) "#tcl.fi #suomi #yourchan"
#
#
# Set here the file when the quotes are at
set fc(tiedosto) "/home/user/fc.txt"
#
#
# The trigger
set fc(trigger) "!fc"
#
#
# Flags needed to use the script
set fc(flagit) "-|-"
#
#
# Only for ops (@)?
# 1 = ops only
# 0 = everyone
set fc(tarviixop) "0"
#
#
########



###
# Script (do not touch plz)
###

bind pub $::fc(flagit) $::fc(trigger) pub:fc
proc pub:fc {nick host hand chan text} {
 global fc 
 if {[lsearch $fc(kanava) [string tolower $chan]] == "-1"} { return 0 }
 set fc(nextline) 0
 set nimi ""
 set quote ""
 set found 0
 if {$text == ""} {
  set rand [rand 1329]
 } elseif {[string is digit $text]} {
  if {$text > 1328||!$text} { putmsg $chan "Insufficient number (quotes: 1328)"; return 0 }
  set rand $text
 } else {
  set quotenums ""
  set rand "-1"
  set pattern $text
 }
 set file [open $fc(tiedosto) r]
 set x 0; set z 0
 while {![eof $file]} {
  set line [gets $file]
  if {$line == ""} {
   if {$fc(nextline) == 1} {
    if {$rand == "-1"} {
     if {[string match -nocase $pattern "$nimi $quote"]} {
      lappend quotenums $x
      set ainoonimi "$nimi"
      set ainooquote "$quote"
      set ainoonum $x
      set fc(nextline) 0
      set nimi ""
      set quote ""
      continue
     } else { set fc(nextline) 0; set nimi ""; set quote ""; continue }
    } elseif {$rand == "$x"} {
     set found 1; break
    } else { 
     set nimi ""; set quote ""; set fc(nextline) 0; continue
    }
   } else {
    continue
   }
  }
  set line1 [string map {\" \\"} $line] 
  set 1 [lindex [split $line1] 0]
  if {$fc(nextline) == 1} {
   lappend quote $line
   set found 1
  }
  if {[string match *:* $line]} {continue}
  if {$1 == "INT." || $1 == "PG" || $1 == "EXT."} {continue}
  if {[string is upper [string map {" " ""} $line]]||$line=="JACK (V.O.)"||$line=="MARLA (O.S.)"||$line=="TYLER (O.S.)"} {
   incr x
   set nimi "[ekaisol $line]"
   set fc(nextline) 1
  }
 }
 if {$rand == "-1"} {
  if {[llength $quotenums] == 1} {
   putmsg $chan "\"($ainoonimi) [join $ainooquote]\" < $ainoonum" 
  } elseif {[llength $quotenums] >= 2} { 
   putmsg $chan "Quotes found < $quotenums"
  } else { putmsg $chan "No matches were found." }
 } elseif {$found} { 
  putmsg $chan "\"($nimi) [join $quote]\" < $x"
  set found 0
 } else { putmsg $chan "No." }
 set fc(nextline) 0
 close $file
 return 1
}
putlog "FightClub v1.2 Loaded :: BouBBIN \002#tcl.fi\002 @ QuakeNet"
putlog "`--> $::fc(trigger) @ $::fc(kanava)"
