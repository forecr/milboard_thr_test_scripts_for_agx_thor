#!/bin/bash
if [ "$(whoami)" != "root" ] ; then
	echo "Please run as root"
	exit 1
fi

# Get the channel number from the first index
SERIAL_CHANNEL=0
SERIAL_PORT=ttyAMA9
RS422_232=gpio704
RS422_232_NUM=704
TERM=gpio705
TERM_NUM=705
if [ $# -eq 0 ]; then
	echo "Selecting channel-$SERIAL_CHANNEL"
fi
if [ $# -eq 1 ]; then
	case $1 in
		0 )
			SERIAL_CHANNEL=0
			SERIAL_PORT=ttyAMA9
			RS422_232=gpio704
			RS422_232_NUM=704
			TERM=gpio705
			TERM_NUM=705
			;;
		1 )
			SERIAL_CHANNEL=1
			SERIAL_PORT=ttyAMA10
			RS422_232=gpio706
			RS422_232_NUM=706
			TERM=gpio707
			TERM_NUM=707
			;;
		2 )
			SERIAL_CHANNEL=2
			SERIAL_PORT=ttyUTC1
			RS422_232=gpio708
			RS422_232_NUM=708
			TERM=gpio709
			TERM_NUM=709
			;;
		3 )
			SERIAL_CHANNEL=3
			SERIAL_PORT=ttyAMA5
			RS422_232=gpio710
			RS422_232_NUM=710
			TERM=gpio711
			TERM_NUM=711
			;;
		* )
			echo "Wrong choice"
			;;
	esac

	echo "Selecting channel-$SERIAL_CHANNEL"
fi
if [ $# -gt 1 ]; then
	echo "Please type the channel number. Please run as:"
	echo "sudo $0 [0-7]"
	echo "Quitting ..."
	exit 1
fi

sudo echo $RS422_232_NUM > /sys/class/gpio/export
sudo echo $TERM_NUM > /sys/class/gpio/export

sudo echo high > /sys/class/gpio/$RS422_232/direction
sudo echo low > /sys/class/gpio/$TERM/direction

sudo gtkterm -p /dev/$SERIAL_PORT -s 115200

sudo echo $RS422_232_NUM > /sys/class/gpio/unexport
sudo echo $TERM_NUM > /sys/class/gpio/unexport

