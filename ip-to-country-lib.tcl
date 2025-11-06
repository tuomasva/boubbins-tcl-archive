bind pub - !maa maa:pub
proc maa:pub {nick host hand chan text} {
 if {$text==""} {return 0}
 set maa [ip2maa $text]
 if {$maa==""} {putmsg $chan "ip ($text) ei ole tunnistettavissa."; return 0}
 set maannimi [lindex [split $maa ,] end] 
 set maannimi "[string index $maannimi 0][strlwr [string range $maannimi 1 end]]"
 putmsg $chan "ip ($text) => $maannimi ([lindex [split $maa ,] 0]) \[[lindex [split $maa ,] 1]]"
}


proc ip2maa {ipaddr} {
  if {[string match "127.0.0.*" "$ipaddr"] || [string match "0.0.0.0" "$ipaddr"] || [string match "192.168.*" "$ipaddr"] || [string match "10.*" "$ipaddr"] == 1} {
    putlog "Error ip-to-country does not lookup Localhost/LAN ip."
  }
  if {[string match "127.0.0.*" "$ipaddr"] && ![string match "192.168.*" "$ipaddr"] && ![string match "10.*" "$ipaddr"]} {
    return "Localhost"
  }
  if {[string match "192.168.*" "$ipaddr"] && ![string match "10.*" "$ipaddr"] && ![string match "127.0.0.*" "$ipaddr"]} {
    return "LAN class A"
  }
  if {[string match "192.168.*" "$ipaddr"] && ![string match "10.*" "$ipaddr"] && ![string match "127.0.0.*" "$ipaddr"]} {
    return "LAN class C"
  }
  if {![regexp ^\[0-9\]+\.\[0-9\]+\.\[0-9\]+\.\[0-9\]+$ $ipaddr]} {
    putlog "Error ip-to-country lookup, invalid syntax. Usage: \[lookup <ipaddr> <type 0/1/2>\]"
  }
  if {[regexp ^\[0-9\]+\.\[0-9\]+\.\[0-9\]+\.\[0-9\]+$ $ipaddr] && ![string match "0.0.0.0" "$ipaddr"] && ![string match "192.168.*" "$ipaddr"] && ![string match "10.*" "$ipaddr"] && ![string match "127.0.0.*" "$ipaddr"]} {
    if {[lindex [split $ipaddr .] 0] != "" && [lindex [split $ipaddr .] 0] < 256 && [lindex [split $ipaddr .] 1] != "" && [lindex [split $ipaddr .] 1] < 256 && [lindex [split $ipaddr .] 2] != "" && [lindex [split $ipaddr .] 2] < 256 && [lindex [split $ipaddr .] 3] != "" && [lindex [split $ipaddr .] 3] < 256} {
      set code0 [lindex [split $ipaddr .] 0]
      set code1 [lindex [split $ipaddr .] 1]
      set code2 [lindex [split $ipaddr .] 2]
      set code3 [lindex [split $ipaddr .] 3]
      if {$code0 >= 1} {	
        set code0 [format %u [expr $code0*16777216]]
      }
      if {$code1 >= 1} {	
        set code1 [format %u [expr $code1*65536]]
      }
      if {$code2 >= 1} {	
        set code2 [format %u [expr $code2*256]]
      }
      if {$code3 >= 1} {	
        set code3 [format %u [expr $code3*1]]
      }
      set ccode [format %u [expr ($code0+$code1+$code2+$code3)]]
      set rfile [open "ip-to-country.csv" "r"]
      while {[eof $rfile]==0} {
        gets $rfile line
        set sline "[join [lrange [split [split $line ,] \"] 0 end]]"
        set ip0 [lindex $sline 0]
        set ip1 [lindex $sline 1]
        if {$ccode >= $ip0 } {
          if {$ccode <= $ip1} {
            close $rfile
            return "[lindex $sline 4]"
          }    
        }
      }  
    }
  }
}
