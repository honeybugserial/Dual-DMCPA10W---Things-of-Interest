#!/bin/sh

MACHINE=`uname -m`
if [ $MACHINE = "x86_64" ]; then
    export MCU_UART=/dev/ttyUSB0
    export SIBA_DIR=$PWD/..
else
    export MCU_UART=/dev/ttyS1
fi

if test -z "$DBUS_SESSION_BUS_ADDRESS" ; then
    pgrep "/usr/local/bin/dbus-daemon" | xargs kill
    eval `dbus-launch --sh-syntax`
    echo "D-Bus per-session daemon address is: $DBUS_SESSION_BUS_ADDRESS"
fi

#export QT_QPA_PLATFORM="eglfs"
#export QT_QPA_GENERIC_PLUGINS="evdevtouch:/dev/input/event1,evdevkeyboard:/dev/input/event2,evdevmouse:/dev/input/event3"
# export SIBA_DIR=/media/flash/nvm/siba

export LD_LIBRARY_PATH=$SIBA_DIR/lib:$LD_LIBRARY_PATH
export PATH=$SIBA_DIR/bin:$PATH

#Disable sunplus debug,if you want to enable s+ debug,please mark below 
pgrep "logcat" | xargs kill

#pgrep "$SIBA_DIR/bin/mcuservice" | xargs kill
#pgrep "$SIBA_DIR/bin/btservice" | xargs kill
#pgrep "$SIBA_DIR/bin/systemservice" | xargs kill
pgrep "$SIBA_DIR/bin/appman" | xargs kill
#pgrep "$SIBA_DIR/bin/appdaemon" | xargs kill

#$SIBA_DIR/bin/mcuservice &
#usleep 200000

#$SIBA_DIR/bin/systemservice &
#$SIBA_DIR/bin/btservice &
$SIBA_DIR/bin/appman --dfb:no-layers-clear
#$SIBA_DIR/bin/appdaemon &
/media/flash/nvm/monitor_sd&
