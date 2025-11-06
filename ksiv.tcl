bind pub - !siv ksin:pub

proc ksiv:pub {nick host hand chan text} {
 return 0
}
proc ksiv:etsi {haku}
 set raw1 [mysql_query "SELECT * FROM `siv` WHERE `sana` = $haku"]
 if {$raw1==""} {
  set raw2 [mysql_query "SELECT * FROM `siv` WHERE `sana` = \%$haku\%"]
  if {$raw2==""} {
   set raw3 [mysql_query "SELECT * FROM `siv` WHERE `merkitys` = %$haku\%"]
   if {$raw3==""} {
    return 0
   } else {
    return "MERKITYS sisälsi sanan matchaus muodossa"
   }
  } else {
   return "SANA sisälsin sanan matchaus muodossa"
  }
 } else {
  return "SANA oli sanan täydellinen kopiokissa"
 }
}

