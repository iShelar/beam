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
- **Pairing:** the Mac creates a WebRTC offer. The page deflates it and shows it as a QR code
  that holds a link. The phone opens the link, and the answer goes back as a second QR that the
  Mac's webcam scans. If there's no camera, you can paste the codes by hand.
- **Local only:** no ICE servers are used by default, so only LAN (mDNS) addresses are tried.
  The optional STUN toggle helps on networks that block mDNS. File data still goes peer to peer.
- **Transfer:** a reliable, ordered RTCDataChannel sends 64 KB chunks, with backpressure based
  on `bufferedAmount`. A screen wake lock keeps Android from sleeping during a transfer.
- **WebAssembly:** `crc32.wat` is compiled to a 237-byte module that's embedded in the page.
  The sender and the receiver each compute CRC-32 over every byte, and the receiver marks the
  file "verified" only when the two values match.

To rebuild the wasm: `npx wat2wasm crc32.wat`, then base64 it into `WASM_B64`.

## Limits
- Both devices must be on the same network. Guest Wi-Fi with client isolation will block it.
- The receiver keeps the file in memory until you press Save, so files of a few GB are fine on
  a Mac but may be too much for low-RAM phones.
- Keep both tabs in the foreground while files transfer.
