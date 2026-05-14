#!/bin/bash
if [ "$(whoami)" != "root" ] ; then
	echo "Please run as root"
	exit 1
fi

sleep_time=0.3

# Get the GPIO number from the first index
GPIO_CHANNEL=0
GPIO_NAME=gpio712
GPIO_INDEX=712
if [ $# -eq 0 ]; then
	echo "Selecting channel-$GPIO_CHANNEL"
fi
if [ $# -eq 1 ]; then
	case $1 in
		0 )
			GPIO_CHANNEL=0
			GPIO_NAME=gpio712
			GPIO_INDEX=712
			;;
		1 )
			GPIO_CHANNEL=1
			GPIO_NAME=gpio713
			GPIO_INDEX=713
			;;
		2 )
			GPIO_CHANNEL=2
			GPIO_NAME=gpio714
			GPIO_INDEX=714
			;;
		3 )
			GPIO_CHANNEL=3
			GPIO_NAME=gpio715
			GPIO_INDEX=715
			;;
		4 )
			GPIO_CHANNEL=4
			GPIO_NAME=gpio716
			GPIO_INDEX=716
			;;
		5 )
			GPIO_CHANNEL=5
			GPIO_NAME=gpio717
			GPIO_INDEX=717
			;;
		6 )
			GPIO_CHANNEL=6
			GPIO_NAME=gpio718
			GPIO_INDEX=718
			;;
		7 )
			GPIO_CHANNEL=7
			GPIO_NAME=gpio719
			GPIO_INDEX=719
			;;
		* )
			echo "Wrong choice"
			;;
	esac

	echo "Selecting channel-$GPIO_CHANNEL"
fi
if [ $# -gt 1 ]; then
	echo "Please type the GPIO number. Please run as:"
	echo "sudo $0 [0-7]"
	echo "Quitting ..."
	exit 1
fi

echo $GPIO_INDEX > /sys/class/gpio/export

read -p "Input or Output (i/o): " IO_CHOICE
case $IO_CHOICE in
	[Ii]* )
		echo in > /sys/class/gpio/$GPIO_NAME/direction
		watch -n 0.1 cat /sys/class/gpio/$GPIO_NAME/value
		;;
	[Oo]* )
		echo out > /sys/class/gpio/$GPIO_NAME/direction
		echo "Channel-$GPIO_CHANNEL OFF"
		echo 0 > /sys/class/gpio/$GPIO_NAME/value
		sleep $sleep_time
		echo "Channel-$GPIO_CHANNEL ON"
		echo 1 > /sys/class/gpio/$GPIO_NAME/value
		sleep $sleep_time
		echo "Channel-$GPIO_CHANNEL OFF"
		echo 0 > /sys/class/gpio/$GPIO_NAME/value
		sleep $sleep_time
		echo "Channel-$GPIO_CHANNEL ON"
		echo 1 > /sys/class/gpio/$GPIO_NAME/value
		sleep $sleep_time
		echo "Channel-$GPIO_CHANNEL OFF"
		echo 0 > /sys/class/gpio/$GPIO_NAME/value
		sleep $sleep_time
		echo "Channel-$GPIO_CHANNEL ON"
		echo 1 > /sys/class/gpio/$GPIO_NAME/value
		;;
	* )
		echo "Wrong choice"
		;;
esac

echo $GPIO_INDEX > /sys/class/gpio/unexport

