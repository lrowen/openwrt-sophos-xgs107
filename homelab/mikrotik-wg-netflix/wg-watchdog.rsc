# MikroTik RB2011 (RouterOS 7.25.1): restart the wg-netflix peer when its handshake
# is stale, flushing the DNS cache first so the DDNS endpoint is re-resolved.
# Apply: /import wg-watchdog.rsc   (or paste in a terminal)
# Remove: /system scheduler remove wg-watchdog ; /system script remove wg-watchdog
/system script add name=wg-watchdog policy=read,write,test source={
:local p [/interface wireguard peers find comment="RPi Casa1"]
:local h [/interface wireguard peers get $p last-handshake]
# last-handshake is type "nil" (not "nothing") when the peer never handshook
:if ([:typeof $h]!="time" || $h>4m) do={
  :log warning "wg-watchdog: handshake stale, flushing dns + restarting peer RPi Casa1"
  /ip dns cache flush
  /interface wireguard peers disable $p
  :delay 2s
  /interface wireguard peers enable $p
}
}
/system scheduler add name=wg-watchdog interval=1m start-time=startup on-event="/system script run wg-watchdog" policy=read,write,test
