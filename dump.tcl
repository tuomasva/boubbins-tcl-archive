# Dumppaa egggdropin user ja chanfilen mysliin (pl. udef chanflag ja invite/exempt)
# lähibbä db :n puhdistusta
# dumppaus puolentunnin välein, sekä user dumppaus
# boubbin 2/4/08
# v1.1

##
# This error happens when you have used mysqlexec command with SQL select command, that normally should return result set. 
# The next mysql command (mysqlsel mysqlexec mysqlmap) causes that error.
# You can use mysqlexec only for (INSER, DELETE and UPDATA Sql commands).
#
# For SELECT command you should use mysqlsel mysqlquerry mysqlmap mysqreceive:
#
# % ::mysql::sel $db "SELECT ID, NAME FROM FRIENDS" -list
# {1 Joe} {2 Phil} {3 John}
#
##


bind time - * dumpctrl
package require mysqltcl

proc dumpctrl {min hour day month year} {
 if {$hour==02&&$min==17} {dumpmysli}
}
proc dumpmysli {{hand ""}} {
 putlog "EKA HAND $hand"
 if {$hand!=""} {dumpuser $hand; return 0} 
 set alkaa [clock clicks]
 save
 global mysliid handle globalflags chan numb flag type chanbans 
 set file [open M0uho.user r]
 set raw [read -nonewline $file]
 close $file
 set skipfirst 0
 foreach f {handle globalflags chan numb flag} {set $f ""}
 array unset chanbans *
 set mysliid [mysqlconnect -host localhost -user botit -password kakka1345 -db botit]
 mysqlexec $mysliid {TRUNCATE TABLE `userlist`}
 mysqlexec $mysliid {TRUNCATE TABLE `bans`}
 mysqlexec $mysliid {TRUNCATE TABLE `chanlist`}
 foreach i [split $raw \n] {
  if {!$skipfirst} {incr skipfirst; continue}
  set checktype [string range $i 0 1]
  if {$checktype=="! "} {
   # chanrec with flags
   # ! #do2                 1178469584 flov
   set chan [lindex [join $i] 1]
   set numb [lindex [join $i] 2]
   set flag [lindex [join $i] end]
  } elseif {$checktype=="--"} {
   # user"record" with multiple infos
   # --$TYPE $blaaaah
   set taip [string range [lindex [split $i] 0] 2 end]
   lappend type($taip) [lrange [split $i] 1 end]
  } elseif {$checktype=="::"} {
   # chan banrecord only chan
   # ::#suomi bans
   set banchan [string range [lindex $i 0] 2 end]
  } elseif {$checktype=="- "} {
   # chan banrecord, ban:host:blaah:lol
   # *!*gersson@*.dhcp.inet.fi:1189449594:+1179081594:1179081606:Mieshuara:chan adv, 120days ban. Expires @ 07/09/07 12:48 <Wups> *
   lappend chanbans($banchan) [lrange [split $i] 1 end]
  } elseif {$checktype=="\$\$"||$checktype=="&&"||$checktype==""} {
   # exempt / invite / "nonewline"
   continue
  } else {
   # handle "cause everything else goes first"
   # boubbin    - hjlmnoptx
   if {$handle!=""} {dumpfuck; unset handle globalflags;}
   foreach q {handle BOTFL BOTADDR HOSTS LASTON INFO XTRA COMMENT flags URL PASS} {set type($q) ""}
   set handle [lindex [join $i] 0]
   set globalflags [lindex [join $i] end]
   # putlog "user collect -> $handle @ $globalflags"
   continue
  }
 }
 dumpbanfuck 
 set file [open M0uho.chan r]
 set raw [read -nonewline $file]
 close $file
 foreach i [split $raw \n] {
  if {[lindex $i 0]!="channel"} {continue}
  if {[lindex $i 1]=="add"} {
   set values1 {}
   set values2 {}
   set chan [lindex $i 2]
   set modeline [lindex $i 3]
   lappend values1 "'$chan', "
   # channel add #sme05l { chanmode +tn idle-kick 0 stopnethack-mode 0 revenge-mode 1 need-op {} need-invite {} need-key {} need-unban {} need-limit {} flood-chan 0:0 flood-ctcp 0:0 flood-join 0:0 flood-kick 0:0
   # flood-deop 0:0 flood-nick 0:0 aop-delay 5:30 ban-time 120 exempt-time 60 invite-time 60 -enforcebans +dynamicbans +userbans -autoop -autohalfop -bitch -greet -protectops -protecthalfops 
   # -protectfriends -dontkickops -statuslog -revenge -revengebot -autovoice -secret -shared -cycle -seen -inactive -dynamicexempts -userexempts -dynamicinvites +userinvites -nodesynch }   
   foreach {setting value} [lrange [split [join $modeline]] 0 37] {lappend values1 "'$value',"}
   foreach setting "[lrange [split [join $modeline]] 38 end]" {set set [string range $setting 1 end]; if {[string match -nocase "-*" $setting]} {lappend values2 "'0',"} {lappend values2 "'1',"} }  
   set values [string trimright [join "$values1 $values2"] ,]
   set WholeFuckingQuery "
    INSERT INTO `botit`.`chanlist` (
    `chan` ,
    `chanmode` ,
    `idle-kick` ,
    `stopnethack-mode` ,
    `revenge-mode` ,
    `need-op` ,
    `need-invite` ,
    `need-key` ,
    `need-unban` ,
    `need-limit` ,
    `flood-chan` ,
    `flood-ctcp` ,
    `flood-join` ,
    `flood-kick` ,
    `flood-deop` ,
    `flood-nick` ,
    `aop-delay` ,
    `ban-time` ,
    `exempt-time` ,
    `invite-time` ,
    `enforcebans` ,
    `dynamicbans` ,
    `userbans` ,
    `autoop` ,
    `autohalfop` ,
    `bitch` ,
    `greet` ,
    `protectops` ,
    `protecthalfops` ,
    `protectfriends` ,
    `dontkickops` ,
    `statuslog` ,
    `revenge` ,
    `revengebot` ,
    `autovoice` ,
    `secret` ,
    `shared` ,
    `cycle` ,
    `seen` ,
    `inactive` ,
    `dynamicexempts` ,
    `userexempts` ,
    `dynamicinvites` ,
    `userinvites` ,
    `nodesynch`
    )
    VALUES (
     $values
    );
   "
   mysqlexec $mysliid "$WholeFuckingQuery"  
  }
 }
 mysqlclose $mysliid
 set kului [expr ([clock clicks] - $alkaa)/1000000.0]
 putlog "\002Dump done -> $kului\s"
}
proc dumpfuck {} {
 global mysliid handle globalflags chan numb flag type
 # Pelkkä userdumppi, STAATISET KENTÄT! WOOHOO!

 # EXSAMPPELI:
 # mysqlexec $mysliid {INSERT INTO testi SET perse = 'goatse'}
 # INSERT INTO `botit`.`userlist` (
 # `handle` ,
 # `BOTFL` ,
 # `BOTADDR` ,
 # `HOSTS` ,
 # `LASTON` ,
 # `INFO` ,
 # `XTRA` ,
 # `COMMENT` ,
 # `flags` ,
 # `URL` ,
 # `PASS`
 # )
 # VALUES (
 # 'boubbin', '', '', '*!boubbin@*.com', '1023151561', '', 'created 1143812995 greet-#sme05l koubuntu on mun BitchX greet-#do2 Alik Verti sun alikessuna -- Älytön 
 # riski.', '', 'boubbin@gmail.com', '', '+pH512.hHnal/'
 # );
 set type(XTRA) [string map {' \\'}  $type(XTRA)]
 set flags [lindex [split [chattr $handle #suomi] |] end]
 set WholeFuckingQuery "
  INSERT INTO `botit`.`userlist` (
  `handle` ,
  `BOTFL` ,
  `BOTADDR` ,
  `HOSTS` ,
  `LASTON` ,
  `INFO` ,
  `XTRA` ,
  `COMMENT` ,
  `flags` ,
  `URL` ,
  `PASS`,
  `globalflags`
  )
  VALUES (
   '$handle', '$type(BOTFL)', '$type(BOTADDR)', '$type(HOSTS)', '$type(LASTON)', '$type(INFO)',  '$type(XTRA)', '$type(COMMENT)', '$flags', '$type(URL)', '$type(PASS)', '$globalflags'
  );
 "
 mysqlexec $mysliid "$WholeFuckingQuery"
}
proc dumpbanfuck {} {
 global mysliid chanbans
 # t'ssä muuttujassa kaikkien kannujen kaikki bannit -> $chanbans($banchan)
 foreach i [array names chanbans] {
  # kannu == $i
  foreach o $chanbans($i) {
   # bannirivi == $o
   set chan $i
   set host [lindex [split $o :] 0]
   set activeonchan [lindex [split $o :] 1]
   set settime [lindex [split $o :] 2]
   set expiretime [lindex [split $o :] 3]
   set setbywho [lindex [split $o :] 4]
   set reason [lrange [join [split $o :]] 5 end]
   if {[string match -nocase "*\\**" $activeonchan]} {set stick 1} {set stick 0}
   set reason [string map {' \\'}  $reason]
   set WholeFuckingQuery "
    INSERT INTO `botit`.`bans` (
     `chan` ,
     `host` ,
     `activeonchan` ,
     `settime` ,
     `expiretime` ,
     `setbywho` ,
     `reason` ,
     `stick`
    )
    VALUES (
     '$chan', '$host', '$activeonchan', '$settime', '$expiretime', '$setbywho', '$reason', '$stick'
    );
   "
    mysqlexec $mysliid "$WholeFuckingQuery"
  }
 }
}
proc dumpuser {hand} {
 # % ::mysql::sel $mysliid "SELECT ID, NAME FROM FRIENDS" -list
 # {1 Joe} {2 Phil} {3 John}
 putlog "MYSLIHAND -> $hand"
 if {![validuser $hand]} {putlog "myslin user dump, eio validi user -> $hand <-"; return 0}
 set alkaa [clock clicks]
 set result ""
 set query "SELECT handle FROM `userlist` WHERE `handle` = '$hand'"
 set mysliid [mysqlconnect -host localhost -user botit -password kakka1345 -db botit]
 set result [mysqlsel $mysliid "$query" -list]
 set handle $hand
 set botfl [getuser $hand botfl]
 set botaddr [getuser $hand botaddr]
 set hosts [getuser $hand hosts]
 set laston [getuser $hand laston]
 set info [getuser $hand info]
 set xtra [getuser $hand xtra]
 set comment [getuser $hand comment]
 set flags [lindex [split [chattr $hand #suomi] |] end]
 set url ""
 set pass [getuser $hand pass]
 set globalflags [chattr $hand]
 set xtra [string map {' \\'}  $xtra]
 if {$result==""} {
  set WholeFuckingQuery "
   INSERT INTO `botit`.`userlist` (
   `handle` ,
   `BOTFL` ,
   `BOTADDR` ,
   `HOSTS` ,
   `LASTON` ,
   `INFO` ,
   `XTRA` ,
   `COMMENT` ,
   `flags` ,
   `URL` ,
   `PASS`,
   `globalflags`
   )
   VALUES (
    '$handle', '$botfl', '$botaddr', '$hosts', '$laston', '$info',  '$xtra', '$comment', '$flags', '$url', '$pass', '$globalflags'
   );
  "
 } else {
  set WholeFuckingQuery "
   UPDATE `botit`.`userlist` 
   SET `BOTFL` = '$botfl', 
   `BOTADDR` = '$botaddr',
   `HOSTS` = '$hosts',
   `LASTON` = '$laston',
   `INFO` = '$info',
   `XTRA` = '$xtra',
   `COMMENT` = '$comment',
   `flags` = '$flags',
   `URL` = '$url',
   `PASS` = '$pass',
   `globalflags` = '$globalflags'
    WHERE `handle` = '$hand';
  "
 }
 mysqlexec $mysliid $WholeFuckingQuery
 mysqlclose $mysliid 
 set kului [expr ([clock clicks] - $alkaa)/1000000.0]
 putlog "(user)dump @ $kului\ms"
 return 1
}
