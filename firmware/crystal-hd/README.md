# Firmware of the Broadcom Crystal HD video decoder

`bcm70015fw.bin` is the program that runs inside the BCM70015 chip and decodes the
video. The chip forgets it without power, so the driver loads it before each use;
the chip takes only a file with Broadcom's signature, so there is no open one.

It is Broadcom's, unchanged. `LICENSE` is their licence: it may be passed on
unchanged, together with that text. The package has it as `BCM70015.FW`, the text as
`BCM70015.TXT`. `SOURCE.TXT` goes into the package too: it says where the source of
the driver itself is (GPL v2).

- From: Debian's source package `firmware-crystalhd` 0.0~git20120110.fdd2f19-1
  ([snapshot.debian.org](https://snapshot.debian.org/package/firmware-crystalhd/0.0~git20120110.fdd2f19-1/)),
  which took it and the licence from Broadcom's Linux driver.
- Size: 864276 bytes
- SHA-256: `8bf3a68f5c64686358a52274e40911a88c7f8c67ecbf6cf1557a49b4d7bc67c9`
