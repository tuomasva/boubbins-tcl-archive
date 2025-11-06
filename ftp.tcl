package require ftp 2.0

set upload(polku) {/home/boubbin/own/}
set upload(pass) {tuneman234}
set upload(user) {boubbin}
set upload(ftp) {shell.daug.net}

if {[set conn [ftp::Open $::upload(ftp)  $::upload(user) $::upload(pass)]]!="-1"} {
 set files [glob $::upload(polku)]
 putlog $files
 foreach i $files {
  putlog "...$i"
  ftp::Put $conn $::upload(polku)$i /public_html/test/$i
  file delete $::upload(polku)$i
 }
 ftp::Close $conn
} else {putlog "JOKU VIRGHE NIINQ"}
