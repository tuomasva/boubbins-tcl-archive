##   #  ####       ##      ##
#:: Something to Migueelo ::#
##      ##    ###     #    ##

#Kannu jos t‰‰ paska toimii
set topic(chan) "#suomi.testi"

#Topic johon toi shitti lis‰t‰‰n
set topic(topic) "Botti-palvelu - To serve and protect :p | Request: 1. /msg JeppeBot email <your@email.com> 2. /msg JeppeBot Accept 3. http://www.bot-request.ma.cx/ | "

#Toimii vaan jos sul on global +n tai kannu +n flagi, muuta jos haluut.
bind pubm n|n "$topic(chan) *" topic:pubm

proc topic:pubm {nick host hand chan text} {
 set 1 "[string tolower [lindex [split $text] 0]]"
 if {$1 == "!eggdrop"} {
  topic:eggdrop [lindex [split $text] 1]
 } elseif {$1 == "!oer"} {
  topic:oer [lindex [split $text] 1]
 } elseif {$1 == "!natasha"} {
  topic:natasha [lindex [split $text] 1]
 } else { return 0 }
}
proc topic:eggdrop {text} {
 global topic
 if {[string is digit $text]} {
  set topic(eggdropsup) "$text"
  topic:update
  return 1
 }
}
proc topic:oer {text} {
 global topic
 if {[string is digit $text]} {
  set topic(oersup) "$text"
  topic:update
  return 1
 }
}
proc topic:natasha {text} {
 global topic
 if {[string is digit $text]} {
  set topic(natashasup) "$text"
  topic:update
  return 1
 }
}
proc topic:update {} {
 global topic
 set tmp "$topic(topic) Bots up ::"
 if {[info exists topic(natashasup)]} {
  if {$topic(natashasup)} {
   append tmp " Natasha: $topic(natashasup)"
  }
 }
 if {[info exists topic(eggdropsup)]} {
  if {$topic(eggdropsup)} {
   append tmp " Eggdrop: $topic(eggdropsup)"
  }
 }
 if {[info exists topic(oersup)]} {
  if {$topic(oersup)} {
   append tmp " Oer: $topic(oersup)"
  }
 }
 putserv "TOPIC $topic(chan) :[join $tmp]"
 return 1
}
