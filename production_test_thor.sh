#!/bin/bash
if [ "$(whoami)" != "root" ] ; then
	echo "Please run as root"
	echo "Quitting ..."
	exit 1
fi

T4000_DETECTED=false
if [ "$(lshw -c system -short | grep -c 'T4000')" == "0" ]; then
	T4000_DETECTED=false
else
	T4000_DETECTED=true
fi

# Check the scipts' folder
SCRIPTS_FOLDER=${PWD}
if [ $# -eq 1 ]; then
	SCRIPTS_FOLDER=$1
fi
if [ $# -gt 1 ]; then
	echo "Please type test scripts' folder path"
	echo "Please run as:"
	echo "sudo $0 <test_scripts'_full_path>"
	echo "Quitting ..."
	exit 1
fi
if [ -d "$SCRIPTS_FOLDER" ]; then
	if [ "${SCRIPTS_FOLDER: -1}" != "/" ]; then
		SCRIPTS_FOLDER="$SCRIPTS_FOLDER/"
	fi
	echo "$SCRIPTS_FOLDER folder exists"
	chmod +x $SCRIPTS_FOLDER/iperf3_*.sh
	chmod +x $SCRIPTS_FOLDER/test_*.sh
	echo "All script files made executable"
else
	echo "$SCRIPTS_FOLDER folder does not exist"
	echo "Quitting ..."
	exit 1
fi

function apt_install_pkg {
	REQUIRED_PKG=$1
	PKG_OK=$(dpkg-query -W --showformat='${Status}\n' $REQUIRED_PKG|grep "install ok installed")
	echo "Checking for $REQUIRED_PKG: $PKG_OK"
	if [ "" = "$PKG_OK" ]; then
		echo ""
		echo "$REQUIRED_PKG not found. Setting it up..."
		sudo apt-get --yes install $REQUIRED_PKG 

		PKG_OK=$(dpkg-query -W --showformat='${Status}\n' $REQUIRED_PKG|grep "install ok installed")
		echo ""
		echo "Checking for $REQUIRED_PKG: $PKG_OK"

		if [ "" = "$PKG_OK" ]; then
			echo ""
			echo "$REQUIRED_PKG not installed. Please try again later"
			exit 1
		fi

	fi
}

# Check GtkTerm installed
apt_install_pkg 'gtkterm'

# Check gpiod installed
apt_install_pkg 'gpiod'


function check_nvgetty_service {
	echo -n "nvgetty.service status: "
	if [ "$(systemctl is-enabled nvgetty.service)" = "enabled" ]; then 
		echo "enabled"
		sleep 2
		sudo systemctl disable nvgetty.service
		echo "Service disabled, rebooting now ..."
		sleep 10
		sudo reboot
	elif [ "$(systemctl is-enabled nvgetty.service)" = "disabled" ]; then
		echo "disabled"
	else 
		echo "Failed to get unit file state -> No such file or directory"
		echo "Skipping..."
	fi
}


function test_menu {
	continue_test=true

	while $continue_test; do
		sleep 1
		echo ""
		echo "****************************"
		echo "*** Production Test Menu ***"
		echo "1) Previous Tests"
		echo "2) Disks (M.2 SSD and SD card) Test"
		echo "3) Network Speed Test"
		echo "4) Local Network Test (iperf3)"
		echo "5) Public Network Test (ping)"
		echo "6) USB Test"
		echo "7) RS-232 CH0 Test"
		echo "8) RS-422 CH0 Test"
		echo "9) RS-232 CH1 Test"
		echo "10) RS-422 CH1 Test"
		echo "11) RS-232 CH2 Test"
		echo "12) RS-422 CH2 Test"
		echo "13) RS-232 CH3 Test"
		echo "14) RS-422 CH3 Test"
		echo "15) Digital I/O CH0 Test"
		echo "16) Digital I/O CH1 Test"
		echo "17) Digital I/O CH2 Test"
		echo "18) Digital I/O CH3 Test"
		echo "19) Digital I/O CH4 Test"
		echo "20) Digital I/O CH5 Test"
		echo "21) Digital I/O CH6 Test"
		echo "22) Digital I/O CH7 Test"
		echo "23) Fan Test"
		echo "24) 6-AXIS IMU & Temperature Sensor Test"
		if ! $T4000_DETECTED; then
			echo "25) CAN Bus CH0 (Transmit) Test"
			echo "26) CAN Bus CH0 (Receive) Test"
			echo "27) CAN Bus CH1 (Transmit) Test"
			echo "28) CAN Bus CH1 (Receive) Test"
			echo "29) CAN Bus CH2 (Transmit) Test"
			echo "30) CAN Bus CH2 (Receive) Test"
			echo "31) CAN Bus CH3 (Transmit) Test"
			echo "32) CAN Bus CH3 (Receive) Test"
		fi
		read -p "Type the test number (or quit) [1/.../q]: " choice
		echo ""

		case $choice in
			1 )
				echo "* Set the device in recovery mode, connect recovery USB and check the device in recovery mode with lsusb"
				echo "*     0955:7026 for AGX Thor T5000"
				echo "*     0955:7226 for AGX Thor T4000"
				echo "* Reset the device, connect Debug USB and check the serial connection"
				;;
			2 )
				echo "Check M.2 SSD and SD card detected"
				gnome-terminal -- gnome-disks
				;;
			3 )
				echo "Network Speed Test"
				gnome-terminal -- $SCRIPTS_FOLDER/test_net_speed.sh
				;;
			4 )
				echo "Local Network Test"
				read -p "Server or Client (s/c): " network_choice
				case $network_choice in
					[Ss]* )
						gnome-terminal -- $SCRIPTS_FOLDER/iperf3_server.sh
						;;
					[Cc]* )
						gnome-terminal -- $SCRIPTS_FOLDER/iperf3_client.sh
						;;
					* )
						echo "Wrong choice"
						;;
				esac
				;;
			5 )
				echo "Public Network Test"
				gnome-terminal -- $SCRIPTS_FOLDER/test_public_net.sh
				;;
			6 )
				echo "USB Test"
				gnome-terminal -- watch -n 0.1 lsusb
				;;
			7 )
				echo "RS-232 CH0 Test"
				check_nvgetty_service
				sudo gnome-terminal -- $SCRIPTS_FOLDER/test_rs232_thor.sh 0
				;;
			8 )
				echo "RS-422 CH0 Test"
				check_nvgetty_service
				sudo gnome-terminal -- $SCRIPTS_FOLDER/test_rs422_thor.sh 0
				;;
			9 )
				echo "RS-232 CH1 Test"
				check_nvgetty_service
				sudo gnome-terminal -- $SCRIPTS_FOLDER/test_rs232_thor.sh 1
				;;
			10 )
				echo "RS-422 CH1 Test"
				check_nvgetty_service
				sudo gnome-terminal -- $SCRIPTS_FOLDER/test_rs422_thor.sh 1
				;;
			11 )
				echo "RS-232 CH2 Test"
				check_nvgetty_service
				sudo gnome-terminal -- $SCRIPTS_FOLDER/test_rs232_thor.sh 2
				;;
			12 )
				echo "RS-422 CH2 Test"
				check_nvgetty_service
				sudo gnome-terminal -- $SCRIPTS_FOLDER/test_rs422_thor.sh 2
				;;
			13 )
				echo "RS-232 CH3 Test"
				check_nvgetty_service
				sudo gnome-terminal -- $SCRIPTS_FOLDER/test_rs232_thor.sh 3
				;;
			14 )
				echo "RS-422 CH3 Test"
				check_nvgetty_service
				sudo gnome-terminal -- $SCRIPTS_FOLDER/test_rs422_thor.sh 3
				;;
			15 )
				echo "Digital I/O CH0 Test"
				sudo gnome-terminal -- $SCRIPTS_FOLDER/test_digital_io_thor.sh 0
				;;
			16 )
				echo "Digital I/O CH1 Test"
				sudo gnome-terminal -- $SCRIPTS_FOLDER/test_digital_io_thor.sh 1
				;;
			17 )
				echo "Digital I/O CH2 Test"
				sudo gnome-terminal -- $SCRIPTS_FOLDER/test_digital_io_thor.sh 2
				;;
			18 )
				echo "Digital I/O CH3 Test"
				sudo gnome-terminal -- $SCRIPTS_FOLDER/test_digital_io_thor.sh 3
				;;
			19 )
				echo "Digital I/O CH4 Test"
				sudo gnome-terminal -- $SCRIPTS_FOLDER/test_digital_io_thor.sh 4
				;;
			20 )
				echo "Digital I/O CH5 Test"
				sudo gnome-terminal -- $SCRIPTS_FOLDER/test_digital_io_thor.sh 5
				;;
			21 )
				echo "Digital I/O CH6 Test"
				sudo gnome-terminal -- $SCRIPTS_FOLDER/test_digital_io_thor.sh 6
				;;
			22 )
				echo "Digital I/O CH7 Test"
				sudo gnome-terminal -- $SCRIPTS_FOLDER/test_digital_io_thor.sh 7
				;;
			23 )
				echo "Fan Test"
				sudo gnome-terminal -- $SCRIPTS_FOLDER/test_fan.sh
				;;
			24 )
				echo "6-AXIS IMU & Temperature Sensor Test"
				sudo gnome-terminal -- $SCRIPTS_FOLDER/test_wsen_isds_imu.sh -i 0.1
				;;
			25 )
				echo "CAN Bus CH0 (Transmit) Test"
				sudo gnome-terminal -- $SCRIPTS_FOLDER/test_can0_transmit_thor.sh
				;;
			26 )
				echo "CAN Bus CH0 (Receive) Test"
				sudo gnome-terminal -- $SCRIPTS_FOLDER/test_can0_receive_thor.sh
				;;
			27 )
				echo "CAN Bus CH1 (Transmit) Test"
				sudo gnome-terminal -- $SCRIPTS_FOLDER/test_can1_transmit_thor.sh
				;;
			28 )
				echo "CAN Bus CH1 (Receive) Test"
				sudo gnome-terminal -- $SCRIPTS_FOLDER/test_can1_receive_thor.sh
				;;
			29 )
				echo "CAN Bus CH2 (Transmit) Test"
				sudo gnome-terminal -- $SCRIPTS_FOLDER/test_can2_transmit_thor.sh
				;;
			30 )
				echo "CAN Bus CH2 (Receive) Test"
				sudo gnome-terminal -- $SCRIPTS_FOLDER/test_can2_receive_thor.sh
				;;
			31 )
				echo "CAN Bus CH3 (Transmit) Test"
				sudo gnome-terminal -- $SCRIPTS_FOLDER/test_can3_transmit_thor.sh
				;;
			32 )
				echo "CAN Bus CH3 (Receive) Test"
				sudo gnome-terminal -- $SCRIPTS_FOLDER/test_can3_receive_thor.sh
				;;
			[Qq]* )
				echo "Quitting ..."
				exit 1
				;;
			* )
				echo "Wrong choice"
				;;
		esac
	done
}


test_menu

