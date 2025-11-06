bind pubm - "#% Sophia *" vittu                                                                                 
proc vittu {nick host hand chan text} {                                                                         
	set 1 "[string tolower [lindex "[split $text]" 1]]"                                                     
	set 2 "[string tolower [lindex "[split $text]" 2]]"                                                     
	set 3 "[string tolower [lindex "[split $text]" 3]]"                                                     
	if {[string match "op*" "$1"]} {                                                                        
		if {[matchattr $hand *|o $chan]} {                                                              
			pushmode $chan +o $nick                                                                 
			return                                                                                  
		}                                                                                               
	} elseif {[string match "v*" "$1"]} {                                                                   
		if {[matchattr $hand *|v $chan] || [matchattr $hand *|o $chan]} {                               
			pushmode $chan +v $nick                                                                 
			return                                                                                  
		}                                                                                               
	} elseif {[string match "dev*" "$1"]} {                                                                 
		pushmode $chan -v $nick                                                                         
		return                                                                                          
	} elseif {[string match "d*op*" $1]} {                                                                  
		pushmode $chan -o $nick                                                                         
		return                                                                                          
	} elseif {$1 == "ban"} {                                                                                
		if {[matchattr $hand *|o $chan]} {                                                              
			if {[onchan $2 $chan]} {                                                                
				putquick "MODE $chan +b [maskhost [getchanhost $2]]"                            
				if {[string is digit "$3"] && [string length "$3"] == "1"} {                    
					putquick "KICK $chan $2 :[join $3.reason]"                              
					return                                                                  
				} else { putquick "KICK $chan $2 :[join [lrange [split $text] 3 end]]"; return }
			} else { putquick "MODE $chan +b $2"; return }                                          
		} else { putserv "NOTICE $nick :You don't have access to this command"; return }                
	} elseif {$1 == "kick"} {                                                                               
		if {[matchattr $hand *|o $chan]} {                                                              
			if {![onchan $2 $chan]} { return }                                                      
			if {[string is digit "$3"] && [string length "$3"] == "1"} {                            
				putquick "KICK $chan $2 :[join $3.reason]"                                      
				return                                                                          
			} else { putquick "KICK $chan $2 :[join [lrange [split $text] 3 end]]"; return }        
		} else { putserv "NOTICE $nick :You don't have access to this command"; return }                                                                                                                      
        } elseif {$1 == "mode"} {                                                                                       
	        if {[matchattr $hand *|o $chan]} {                                                                      
		         putserv "MODE $chan [lrange [split $text] 2 end]"                                               
		         return                                                                                          
	        } else { putserv "NOTICE $nick :You don't have access to this command"; return }                        
       }                                                                                                               
}                                                                                                               
                                                                                                                
                                                                                                                