proc rl list {	
  	   set l [llength $list]	
  	   for {set i 0} {$i<=$l} {incr i} {	
  	      set x [lindex $list [set p [expr {int(rand()*$l)}]]]	
  	      set list [lreplace $list $p $p]	
  	      set list [linsert $list [expr {int(rand()*$l)}] $x]	
  	   }	
  	   return $list	
}
