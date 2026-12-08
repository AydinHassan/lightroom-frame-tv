# Lightroom → Samsung Frame TV

A Lightroom Classic publish service that sends photos straight to the Art Mode "My Photos" on a Samsung The Frame TV over your local network. No phone, no USB stick.

- Photos are shown without a matte and displayed as soon as they are uploaded.
- Edit a published photo and re-publish: the old version on the TV is replaced.
- Remove a photo from the collection and publish: it is deleted from the TV.

Tested on a 2024 Frame (LS03D) with Lightroom Classic on macOS.

## Install

1. Download or clone this repo.
2. In Terminal, run the setup script (needs Python 3, which macOS offers to install if missing):
   ```
   sh FrameTV.lrplugin/setup.sh
   ```
3. In Lightroom: **File → Plug-in Manager → Add**, and pick the `FrameTV.lrplugin` folder.
   Tip: in the folder chooser, press **⌘⇧G** to paste a path.

## Set up

1. Find your TV's IP address: on the TV, **Settings → General → Network → Network Status → IP Settings**.
2. In the **Library** module, open the **Publish Services** panel on the left (below Collections), click **Set Up…** next to Samsung Frame TV, enter the IP and save.
3. Drag photos into the **Frame TV** collection and click **Publish**.

The first time you publish:
- macOS asks whether Lightroom may find devices on your local network. Allow it.
- The TV asks whether to allow "Lightroom". Accept it on the TV within 60 seconds.

## Tips

- Crop to 16:9 so the photo fills the screen. Exports are sized to fit 3840×2160.
- Want a different edit for the TV? Make a virtual copy (⌘'), edit that, and publish only the copy.
- Edits never publish by themselves: edited photos wait under "Modified Photos to Re-Publish" until you click Publish.

## How it works

The Lua plugin renders JPEGs and hands them to `frame.py`, which talks to the TV using [samsungtvws](https://github.com/xchwarze/samsung-tv-ws-api).

## License

MIT
