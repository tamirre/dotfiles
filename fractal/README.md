1. Run the Axe-Fx-II-Usb-Driver-Setup/axefx2setup.sh to copy the 
.hex file into the correct directory and create a udev rule.
2. Install fxload via pacman or yay
3. Run the following command:
  sudo fxload -t fx2 \
  -I /usr/share/usb/FractalAudio/axefx2/axefx2load.hex \
  -d 2466:0003
And check with lsusb if the fractal axe fx entry shows 2466:8003. If yes it is 
registered.
4. To make it register on connection/boot change the udev rule in /etc/udev/rules.d/55-fractalaudio.rules to:
ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="2466", ATTR{idProduct}=="0003", RUN+="/usr/bin/fxload -t fx2 -I /usr/share/usb/FractalAudio/axefx2/axefx2load.hex -d $env{DEVNAME}"
5. Install the axe-edit.exe via lutris and run with wine
