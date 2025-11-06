bind pubm - "#% QQ *" helper_juttu
proc helper_juttu {nick host hand chan text} {
 set 1 "[lindex [split $text] 1]"
 set 2 "[lindex [split $text] 2]"
 set 3 "[lindex [split $text] 3]"
 set 4 "[lindex [split $text] 4]"
 if {$1 == ""} { return }
 if {$1 == "addhelper"} {
  if {![matchattr $hand n|n $chan] || ![onchan $2 $chan]} { return }
  set tmp "0"
  if {![validuser $2] || [nick2hand $2] != "*"} {
   if {[nick2hand $2] == "*"} {
    adduser $2 [maskhost [getchanhost $2]]
    chattr [nick2hand $2] h|mf $chan
    if {[matchattr [nick2hand $2] |m $chan]} {
     putserv "PRIVMSG $chan :$2 added as [nick2hand $2], and status of helper."
     putquick "NOTICE $2 :Hello im Sophia, and $nick has given you status of Script helper!"
     putquick "NOTICE $2 :As helper there are lots of commands you to use. /msg Sophia help"
     return
    } else { putserv "NOTICE $nick :An error occured while adding $2."; return }
   } 
   if {![matchattr [nick2hand $2] |m $chan]} {
    chattr [nick2hand $2] h|mf $chan
    if {[matchattr [nick2hand $2] |m $chan]} {
     putserv "PRIVMSG $chan :$2 added as [nick2hand $2], and status of helper."
     putquick "NOTICE $2 :Hello im Sophia, and $nick has given you status of Script helper!"
     putquick "NOTICE $2 :As helper there are lots of commands you to use. /msg Sophia help"
     return
    } else { putserv "NOTICE $nick :An error occured while adding $2."; return }  
   } else { putserv "PRIVMSG $chan :$2 is already a helper."; return }
  } else {
   putserv "PRIVMSG $chan :User record for that name is already taken, please $2 change your nick and try again."; return 
  }
 }
 if {$1 == "addtrial"} {
  if {![matchattr $hand m|m $chan] || ![onchan $2 $chan]} { return }
  set tmp "0"
  if {![validuser $2] || [nick2hand $2] != "*"} {
   if {[nick2hand $2] == "*"} {
    adduser $2 [maskhost [getchanhost $2]]
    chattr [nick2hand $2] h|vf $chan
    if {[matchattr [nick2hand $2] |v $chan]} {
     putserv "PRIVMSG $chan :$2 added as [nick2hand $2], and status of trial."
     putquick "NOTICE $2 :Hello im Sophia, and $nick has given you status of trial!"
     putquick "NOTICE $2 :As trial there are commands you to use. /msg Sophia help"
     return
    } else { putserv "NOTICE $nick :An error occured while adding $2."; return }
   } 
   if {![matchattr [nick2hand $2] |v $chan]} {
    chattr [nick2hand $2] h|vf $chan 
    if {[matchattr [nick2hand $2] |v $chan]} {
     putserv "PRIVMSG $chan :$2 added as [nick2hand $2], and status of trial."
     putquick "NOTICE $2 :Hello im Sophia, and $nick has given you status of trial!"
     putquick "NOTICE $2 :As trial there are commands you to use. /msg Sophia help"
     return
    } else { putserv "NOTICE $nick :An error occured while adding $2."; return }
   }
   if {[matchattr [nick2hand $2] |m $chan]} {
    putserv "PRIVMSG $chan :$2 is helper, I wont add $2 as trial."; return
   }
  }
  if {[matchattr [nick2hand $2] |v $chan]} {
   putserv "PRIVMSG $chan :$2 is already a trial."; return
  } else {
   putserv "PRIVMSG $chan :User record for that name is already taken, please $2 change your nick and try again."; return 
  }
 }
 if {$1 == "delhelper"} {
  if {![matchattr $hand n|n $chan] || ![onchan $2 $chan]} { return }
  if {[nick2hand $2] == "*" || ![matchattr [nick2hand $2] |m $chan]} {
   putserv "PRIVMSG $chan :I don't recognize $2 as helper."
   return
  }
  if {[matchattr [nick2hand $2] |m $chan]} {
   if {![matchattr [nick2hand $2] |n $chan]} {
    chattr [nick2hand $2] |-mofv $chan
    if {![matchattr [nick2hand $2] |m $chan]} {
     putserv "PRIVMSG $chan :Helper status is now removed from $2"
     set mode ""
     if {[isop $2 $chan]} { set mode "o" }
     if {[isvoice $2 $chan]} { append mode "v" }
     if {$mode != ""} { putquick "MODE $chan -$mode [string repeat "$2 " [string length "$mode"]]" }
     return
    } else { putserv "NOTICE $nick :An error occured while deleting $2."; return }
   } else { putserv "PRIVMSG $chan :$2 is President of $chan, I wont remove him."; return }
  }
 }
 if {$1 == "deltrial"} {
  if {![matchattr $hand n|n $chan] || ![onchan $2 $chan]} { return }
  if {[nick2hand $2] == "*" || ![matchattr [nick2hand $2] |v $chan]} {
   putserv "PRIVMSG $chan :I don't recognize $2 as trial."
   return
  }
  if {[matchattr [nick2hand $2] |m $chan]} {
   putserv "PRIVMSG $chan :$2 is helper not trial."; return
  }
  if {[matchattr [nick2hand $2] |v $chan]} {
   if {![matchattr [nick2hand $2] |n $chan]} {
    chattr [nick2hand $2] |-fv $chan
    if {[chattr [nick2hand $2] $chan] == "hp|-"} {
     putserv "PRIVMSG $chan :Trial status is now removed from $2"
     if {[isvoice $2 $chan]} { putquick "MODE $chan -v $2" }
     return
    } else {
     putserv "NOTICE $nick :An error occured while deleting $2, user flags are still [chattr [nick2hand $2] $chan]"
     return 
    }
   } else { putserv "PRIVMSG $chan :$2 is channel owner, I wont remove him."; return }
  }
 }
 if {$1 == "whois" || $1 == "whoami"} {
  if {$1 == "whoami"} {
   if {[nick2hand $nick] == "*"} {
    putserv "PRIVMSG $chan :You are not known."
    return
   }
   if {[matchattr $hand |n $chan]} {
    putserv "PRIVMSG $chan :You are $hand, and you are President of $chan"
    return
   }
   if {[matchattr $hand |m $chan]} {
    putserv "PRIVMSG $chan :You are $hand, and you are Helper"
    return
   }
   if {[matchattr $hand |v $chan]} {
    putserv "PRIVMSG $chan :You are $hand, and you are Trial"
    return
   }
   if {[matchattr $hand |f $chan]} {
    putserv "PRIVMSG $chan :You are $hand, and you are Friend"
    return
   }
   putserv "PRIVMSG $chan :You are not known."; return
  }
  if {$1 == "whois"} {
   if {[onchan $2 $chan]} {
    if {[nick2hand $2] == "*"} {
     putserv "PRIVMSH $chan :$2 is not known."
     return
    }
    if {[matchattr [nick2hand $2] |n $chan]} {
     putserv "PRIVMSG $chan :$2 is [nick2hand $2], and [nick2hand $2] is President of $chan"
     return
    }
    if {[matchattr [nick2hand $2] |m $chan]} {
     putserv "PRIVMSG $chan :$2 is [nick2hand $2], and [nick2hand $2] is Helper"
     return
    }
    if {[matchattr [nick2hand $2] |v $chan]} {
     putserv "PRIVMSG $chan :$2 is [nick2hand $2], and [nick2hand $2] is Trial"
     return
    }
    if {[matchattr [nick2hand $2] |f $chan]} {
     putserv "PRIVMSG $chan :$2 is [nick2hand $2], and [nick2hand $2] is Friend"
     return
    }
    putserv "PRIVMSG $chan :You are not known."; return
   }
   if {![validuser $2]} {
    if {[matchattr $2 |n $chan]} {
     putserv "PRIVMSG $chan :$2 is President of $chan"
     return
    }
    if {[matchattr $2 |m $chan]} {
     putserv "PRIVMSG $chan :$2 is Helper"
     return
    }
    if {[matchattr $2 |v $chan]} {
     putserv "PRIVMSG $chan :$2 is Trial"
     return
    }
    if {[matchattr $2 |f $chan]} {
     putserv "PRIVMSG $chan :$2 is Friend"
     return
    }
   }
  }
 }
}

