# qr

Turns a short text into the squares of a QR code, in plain [Blood](https://github.com/anomalyco/blood): no
dependencies, no FFI, no capabilities.

- Versions 1 to 10 (21 to 57 squares wide). It picks the smallest one that fits.
- Error correction level M, which survives damage to about 15 percent of the code.
- Up to 213 bytes of any UTF-8 text, or 311 characters when the text has only digits, capitals, spaces and
  `$%*+-./:`.
- All eight masks are scored and the best one is used.

It draws no image: you get the squares and paint them yourself. It has no other levels, no larger versions, and no
separate mode for digits or kanji.

## Use it

```sh
blood pkg add github:rvben/qr.blood@v0.1.0 --name qr
```

```blood
let .Some(code) = qr.encode("https://example.org/") else {
    // The text is empty or too long.
    return
}
for row in 0..code.side {
    for column in 0..code.side {
        let dark = code.dark[row * code.side + column]
        // Paint a square.
    }
}
```

Keep `qr.QUIET` (4) light squares free on every side, or cameras may not find the code. `example/main.blood` shows a
code in the terminal: `make example`.

## Checks

`make check` runs the lints and the tests, some of them against published worked examples. `make read` has 79 codes of
all ten sizes read by Core Image, the decoder of macOS. `make installed` runs the example with the published version and
the command above.

Written from public descriptions of the format, not from the text of ISO/IEC 18004.

Blood is pre-alpha and changes between releases. Tested with 0.0.21 and 0.0.23.

QR Code is a registered trademark of DENSO WAVE INCORPORATED.

## License

MIT, see [LICENSE](LICENSE).
