# DS4 Audio 1.1 for Linux

One Python 3 package for ARM and x86 Linux. The same files run directly or install for your user. The host supplies its native SBC library. No compilation, Python packages or FFmpeg required.

## Quick start

Pair your DualShock 4 with Linux over Bluetooth. Unplug its USB cable, press PS to reconnect and plug headphones into the controller. From the extracted folder run

```sh
./ds4-audio list
./ds4-audio status
./ds4-audio test
./ds4-audio sink
```

The test plays left, right and both twice. Start with the headphones off your ears. Select **DS4_Headphones** for Firefox or your game in your audio mixer. All audio routed there is sent to the headset. Press Ctrl+C to stop and remove the temporary sink. Use one sender at a time. If the earlier temporary service is running on the original PC, stop it first with `systemctl --user stop ds4-youtube`.

## Automatic mode

`./ds4-audio auto` keeps running. When a Bluetooth DS4 with headphones plugged in appears, it creates **DS4_Headphones** and makes it the default output. Pulling the plug or switching the controller off removes the sink, and the desktop falls back to its previous output. Add `--no-default` to leave the default output alone. The systemd service uses this mode.

## Cable or Bluetooth

| Controller | Bluetooth | USB cable |
| --- | --- | --- |
| First generation, 054c:05c4 | This tool | No audio. The controller has no USB sound interface |
| Second generation, 054c:09cc | This tool, unverified | Native USB sound card. Auto mode selects its sink, unverified |

`./ds4-audio status` explains what a cabled controller can do. A WirePlumber rule that disables ALSA cards also hides the second-generation sound card.

## Requirements

Use a normal desktop user with access to the controller's /dev/hidraw device. You need Python 3.9+ with ctypes, libsbc.so.1, BlueZ, and a running PulseAudio or PipeWire-Pulse session with pactl and parec. Typical dependency commands for a configured Bluetooth desktop are

```sh
# Debian, Ubuntu, Raspberry Pi OS
sudo apt install python3 libsbc1 pulseaudio-utils bluez
# Arch and CachyOS
sudo pacman -S --needed python sbc libpulse bluez
# Fedora
sudo dnf install python3 sbc pulseaudio-utils bluez
```

Run `./ds4-audio offline` to check the encoder without a controller. Expect 375 packets and 1500 frames. Run `pactl info` to check the audio session. If access is denied, check the device ACL and your distribution's gamepad udev rules. Avoid running the sender as root.

## Optional user installation

```sh
./install.sh
~/.local/bin/ds4-audio sink
```

For automatic startup on desktops with systemd, stop the foreground sender with Ctrl+C and run

```sh
systemctl --user daemon-reload
systemctl --user enable --now ds4-audio.service
```

The service waits quietly while the controller or headphones are missing and starts within a few seconds of both being present. Check with `journalctl --user -u ds4-audio -n 15`. Stop the service before using test mode. On other systems run the foreground command.

## Removal

If you enabled autostart, run `systemctl --user disable --now ds4-audio.service`. Run `./install.sh upgrade` to replace an older version. Run `./install.sh remove` from this folder, then `systemctl --user daemon-reload` when using systemd. Modified files are preserved.

## Settings and limits

Defaults match the tested v1 setup. Headphone volume 50, digital gain 100%, 8 ms input polling while streaming, 24 ms initial buffer, 32 ms capture latency and 16 ms packets. Stereo SBC uses 32 kHz, joint stereo, SNR, bitpool 48. A standard input request follows every audio packet. Stopping requests normal 4 ms polling. For lower volume run `./ds4-audio sink --volume 35`. For a quieter signal lower `--gain`, in percent. After a stall, stale audio is skipped so the delay does not grow. With multiple controllers use `./ds4-audio sink --mac AA:BB:CC:DD:EE:FF` using an address from list.

Experimental headphone playback only. No microphone. Tested live with the original sender on a first-generation 054c:05c4 controller on x86-64 CachyOS. Also detects 054c:09cc, unverified. ARM hardware remains untested. Occasional audio glitches are possible. A sink left by a forced exit is removed at the next start.

Protocol reference [DS4AudioStreamer](https://github.com/nefarius/DS4AudioStreamer). See the included MIT license.
