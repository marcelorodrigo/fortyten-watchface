DEVICE ?= instinct2
APP := bin/fortyten-watchface
TEST_APP := $(APP).test
KEY ?= $(HOME)/.config/garmin/developer_key.der
CONNECTIQ_HOME ?= $(HOME)/Library/Application Support/Garmin/ConnectIQ
SDK ?= $(shell sed 's|/*$$||' "$(CONNECTIQ_HOME)/current-sdk.cfg")

.PHONY: build run test clean

$(KEY):
	mkdir -p "$(dir $(KEY))"
	openssl genrsa -out "$(KEY).pem" 4096
	openssl pkcs8 -topk8 -inform PEM -outform DER -in "$(KEY).pem" -out "$(KEY)" -nocrypt
	rm "$(KEY).pem"

build: $(KEY)
	mkdir -p bin
	"$(SDK)/bin/monkeyc" -d $(DEVICE) -f monkey.jungle -o "$(APP).prg" -y "$(KEY)" -r

run: build
	"$(SDK)/bin/connectiq" &
	sleep 2
	"$(SDK)/bin/monkeydo" "$(APP).prg" $(DEVICE)

test: $(KEY)
	mkdir -p bin
	"$(SDK)/bin/monkeyc" -d $(DEVICE) -f monkey.jungle -o "$(TEST_APP).prg" -y "$(KEY)" -t
	@if ! pgrep -x simulator >/dev/null; then \
		"$(SDK)/bin/connectiq" >/dev/null 2>&1 & \
		sleep 3; \
	fi
	@"$(SDK)/bin/monkeydo" "$(TEST_APP).prg" $(DEVICE) -t > "$(TEST_APP).log" 2>&1 || true
	@cat "$(TEST_APP).log"
	@grep -q "PASSED (passed=" "$(TEST_APP).log"

clean:
	rm -rf bin
