# Every check runs locally with the same command as in CI.
BLOOD ?= blood

.PHONY: check lint test read example

check: lint test

lint:
	$(BLOOD) check .
	$(BLOOD) lint .
	cd check && $(BLOOD) check .
	cd example && $(BLOOD) check .

test:
	$(BLOOD) test .

# Has codes of every size read by the decoder of macOS. Needs a Mac with Xcode's command line tools.
read:
	mkdir -p .build
	cd check && $(BLOOD) build codes.main -o ../.build/codes --dev
	.build/codes > .build/codes.txt
	swiftc -O check/read.swift -o .build/read
	.build/read < .build/codes.txt

example:
	mkdir -p .build
	cd example && $(BLOOD) build example.main -o ../.build/example --dev
	.build/example
