proc read_nonblocking { filename callback {method 0} {lines_block 10} {break_delay 2} {channel_id 0} {content ""} {line_number 0} } {
   if { $channel_id == 0 } {
      set channel_id [open $filename r]
      putlog "read_nonblocking: opened $filename | $channel_id"
      if { $content == "" } {
      # possible little bug
         set content [list]
      }
   }
   if { [lsearch -exact [file channels] $channel_id] == -1 } {
      error "read_nonblocking: no such channel_id | $filename | $callback | $method | $lines_block | $break_delay | $channel_id | \$content | $line_number | [preprocname]"
   }
   set current_line_number 0
   while { 1 } {
      incr line_number
      incr current_line_number
      if { $current_line_number >= $lines_block } {
         putlog "read_nonblocking: after $break_delay [list read_nonblocking $filename \$callback $method $lines_block $break_delay $channel_id \$content] $line_number"
         after $break_delay [list read_nonblocking $filename $callback $method $lines_block $break_delay $channel_id $content $line_number]
         return 1
      }
      gets $channel_id line
      if { $method == 0 } {
         set callback_ $callback
         lappend callback_ $line
         putlog "read_nonblocking 0: eval $callback_"
         eval $callback_
      } else {
         append line "\n"
         lappend content $line
      }
      if { [eof $channel_id] } {
         putlog "read_nonblocking: closing $filename | $channel_id"
         close $channel_id
         if { $method == 0 } {
         # callback already done
         } else {
            set callback_ $callback
            lappend callback_ $content
            putlog "read_nonblocking 1: eval $callback_"
            eval $callback_
         }
         return 1
      }
   }
}
