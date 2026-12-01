# Host Nextcloud on your Android device without root or Shizuku.

## Install Termux: https://f-droid.org/packages/com.termux/

Download the scripts `install_dependencies_nextcloud.sh`, `setup_nextcloud.sh`, `update_nextcloud.sh`, `start_nextcloud.sh`, `stop_nextcloud.sh` and `uninstall_nextcloud.sh`

Open Termux and run `termux-setup-storage` then open your file manager and add all of the scripts into the Termux directory.

Run the following in this specific order:

### Update Termux packages
```
pkg update && pkg update
```
### Allow executing the scripts
```
chmod +x install_dependencies_nextcloud.sh
chmod +x setup_nextcloud.sh
chmod +x update_nextcloud.sh
chmod +x start_nextcloud.sh
chmod +x stop_nextcloud.sh
```
### Now run the scripts in the following order:
```
./install_dependencies_nextcloud.sh
./setup_nextcloud.sh
./start_nextcloud.sh
```
### To update the instance, run this command:
```
./update_nextcloud.sh
```
### To uninstall the instance, run this command: 
## WARNING: THIS WILL WIPE ALL AND ANY DATA UPLOADED TO NEXTCLOUD
```
chmod +x uninstall_nextcloud.sh
./uninstall_nextcloud,sh
```
Once you're done, you can access it from http://127.0.0.1:8080

You can also access it through Tailscale https://f-droid.org/packages/com.tailscale.ipn/
