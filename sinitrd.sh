#!/bin/bash
if [[ $EUID -ne 0 ]]; then
	echo -e "​💥​ ​💥​ ​💥​ Not running as root. Exiting...​💥​ ​💥​ ​💥​"
	exit 1
fi

#venv magic --> to be cleaned / optimized / upgraded 
if [[ -d ./venv ]]; then
	echo -e "😇​ ./venv found"
	source ./venv/bin/activate
else
	echo -e "🫨​ ./venv not found... creating it and installing requirements.txt"
	python3 -m venv ./venv
	source ./venv/bin/activate
	pip3 install -r ./requirements.txt
fi


CONFIG_FILE="config.yaml"
TAG=$(yq -r '.tag' "$CONFIG_FILE")
PKGS=$(yq -r '.pkgs' "$CONFIG_FILE")
INIT_FILE=$(yq -r '.init_file' "$CONFIG_FILE")
CLEAN=$(yq -r '.clean' "$CONFIG_FILE")


#Will implement a default init file later. It remains in dev for now. 

if [[ $PKGS = "null" ]]; then
	echo "No packages to install"
	touch src/pkgs
else
	jinja2 src/pkgs.j2 $CONFIG_FILE -o src/pkgs
	echo -e "[📦​] To be installed in InitRAMFS: "
	cat src/pkgs | while read line; do echo -e "+ $line"; done

fi

echo -e "🚀​ Now building your InitRAMFS"

if [[ $(yq -r '.kernel' "$CONFIG_FILE") = "install" ]]; then
	jinja2 Containerfiles/install.j2 $CONFIG_FILE -o Containerfiles/install
	podman build --quiet -v $(pwd)/$INIT_FILE:/mnt/init:ro,Z -v /usr/lib/modules/$(uname -r):/mnt/modules:ro,Z -v $(pwd)/src/pkgs:/mnt/pkgs:ro,Z -t sinitrd:$TAG -f Containerfiles/install 
	rm Containerfiles/install
else
	jinja2 Containerfiles/download.j2 $CONFIG_FILE -o Containerfiles/download
	podman build --quiet --no-cache -v $(pwd)/$INIT_FILE:/mnt/init:ro,Z -v $(pwd)/src/pkgs:/mnt/pkgs:ro,Z -t sinitrd:$TAG --build-arg kernelimg=$(yq -r '.kernelimg' "$CONFIG_FILE") -f Containerfiles/download
	rm Containerfiles/download
fi

#Cleaning up
rm src/pkgs
deactivate

img=$(podman image mount sinitrd:$TAG)
cp $img/initramfs.img .
echo -e "🎉​ InitRAMFS generated: ./initramfs.img"
podman image umount sinitrd:$TAG &> /dev/null
if [[ $CLEAN = true ]]; then
	echo -e "⚠️​ Removing sinitrd:$TAG image" 
	podman rmi sinitrd:$TAG
fi
