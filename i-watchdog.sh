#!/bin/bash/

declare -A errors

getPipLink="https://bootstrap.pypa.io/get-pip.py"			# Pip Install Script Link
getPipFileName="getPip.py"									# Pip Install Script File Name
tempDir="wDog"

cmds[pyVer]="python --version"
cmds[pipVer]="pip --version"
cmds[ensPipVer]="python -m ensurepip --version"
cmds[curlVer]="curl --version"
cmds[wgetVer]="wget --version"
cmds[winVer]="$PSVersionTable"
cmds[wDogVer]="pip show watchdog"

cmds[getLatest]="python -m pip install -U watchdog"					# Install "Watchdog"

cmds[useCurl]="curl -sSL $getPipLink -o $getPipFileName"
cmds[useWGet]="wget $getPipLink $getPipFileName"
cmds[useWin]="Invoke-WebRequest $getPipLink $getPipFileName"

startPromps[srt1]="Starting Watchdog Installation..."
startPromps[srt2]="Starting download..."

errs[ERR1]="ERROR 1: Python isn't installed."				# ERROR 1
errs[ERR2]="ERROR 2: Unable to install Watchdog..."			# ERROR 2
errs[ERR3]="ERROR 3: Unable to delete directory..."			# ERROR 3
errs[ERR4]="ERROR 4: Unable to download install script..."	# ERROR 4

#cd /c/dev/Bash												# Change to "dev" Directory

deleteDir()
{
	echo "Would you like to remove the temporary dirctory? (Y/n)"
	read $answer
	if [ $answer == "Y" || $answer == "y" || $answer == "" ]; then
		echo "Removing temp directory..."
		rm -rf $1
		if [ -e $1 ]; then
			${errs[ERR3]}									# Throw Error 3
		else
			echo "Temp directory has been removed."
	else
		echo "Goodbye..."
		return 0
}

downloadSteps()
{
	mkdir $1
	cd $1
	echo ${startPromps[srt2]}
	$2												# Download Pip Install Script
	python $getPipFileName							# Run Pip Install Script with Python
	if [ ${cmds[wDogVer]} ]; then
		deleteDir() $1
	else
		echo ${errs[ERR4]}							# Throw Error 4
}

runDownload()
{
	if [ ${cmds[curlVer]}$? ]; then					# Check if "Curl" is available
		downloadSteps() $tempDir ${cmds[useCurl]} 	# Download using Curl	
	elif [ ${cmds[wgetVer]}$? ]; then				# Check if "Wget" is available
		downloadSteps() $tempDir ${cmds[wgetVer]} 	# Download using Wget
	elif [ ${cmds[winVer]}$? ]; then				# Check if "Invoke-WebRequest" is available
		downloadSteps() $tempDir ${cmds[useWin]} 	# Download using Invoke-WebRequest
	else
		echo ${errs[ERR2]}							# Throw Error 2
	fi
}

if [ ${cmds[pyVer]}$? ]; then						# Check if "Python" is Installed
	if [ ${cmds[pipVer]}$? ]; then 					# Check if "Pip" is Installed
		echo ${startPromps[srt1]}
		${cmds[getLatest]}

	elif [ ${cmds[ensPipVer]}$? ]; then				# If Pip is NOT installed check if "ensurepip" is installed
		python -m ensurepip --upgrade				# Get Latest "ensurepip" if it is
		runDownload()
	else
		echo ${errs[ERR2]}							# Throw Error 2
	fi

else
	echo ${errs[ERR1]}								# Throw Error 1

fi
