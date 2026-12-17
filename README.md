# Beam: local Android to Mac file sharing in the browser

Open `index.html` on both devices. Files go straight between them over your Wi-Fi with
WebRTC. There is no server, no account and no upload.

## Host it (camera scanning needs HTTPS)
Any static HTTPS host works. With GitHub Pages:
1. Create a repo and add `index.html`.
2. Settings → Pages → deploy from the `main` branch.
3. Share the `https://<you>.github.io/<repo>/` link.

The page only serves files. Pairing and transfer happen in the two browsers.

## How it works
- **Pairing (one scan):** the Mac presses *Show code* and gets a 6-character code and a QR.
  The phone either scans the QR or types the code. The free public PeerJS broker
  (0.peerjs.com) passes along the first WebRTC hello only. Once the devices connect, both
  leave the broker and the code stops working.
- **Offline pairing (two scans):** with no internet, the devices swap the deflated WebRTC
  offer and answer as QR codes in both directions.
- **Direct route:** browsers hide a page's LAN IP behind a `.local` name unless the page has
  camera access, and many routers block those lookups. The phone holds camera permission while
  pairing so the browser shares its real LAN IP. The page shows the route it ended up on
  ("direct over Wi-Fi" or "through the router").
- **Transfer:** a reliable, ordered RTCDataChannel sends messages of up to 256 KB (whatever the
  other side accepts), with an 8 MB send buffer. A screen wake lock keeps Android awake.
- **WebAssembly:** `crc32.wat` is compiled to a 237-byte module that's embedded in the page.
  The sender and the receiver each compute CRC-32 over every byte, and the receiver marks the
  file "verified" only when the two values match.

To rebuild the wasm: `npx wat2wasm crc32.wat`, then base64 it into `WASM_B64`.
To test with your own broker: run `npx peer --port 9000` and open `?broker=HOST:9000`.

## Limits
- Both devices must be on the same network. Guest Wi-Fi with client isolation will block it.
- The receiver keeps the file in memory until you press Save, so files of a few GB are fine on
  a Mac but may be too much for low-RAM phones.
- Keep both tabs in the foreground while files transfer.
