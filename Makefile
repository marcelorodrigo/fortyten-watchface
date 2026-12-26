DEVICE ?= instinct2
APP := bin/fortyten-watchface
KEY ?= $(HOME)/.config/garmin/developer_key.der
CONNECTIQ_HOME ?= $(HOME)/Library/Application Support/Garmin/ConnectIQ
SDK ?= $(shell sed 's|/*$$||' "$(CONNECTIQ_HOME)/current-sdk.cfg")

.PHONY: build run clean

$(KEY):
	mkdir -p "$(dir $(KEY))"
	openssl genrsa -out "$(KEY).pem" 4096
	openssl pkcs8 -topk8 -inform PEM -outform DER -in "$(KEY).pem" -out "$(KEY)" -nocrypt
	rm "$(KEY).pem"

build: $(KEY)
	mkdir -p bin
	"$(SDK)/bin/monkeyc" -d $(DEVICE) -f monkey.jungle -o "$(APP).prg" -y "$(KEY)"

run: build
	"$(SDK)/bin/connectiq" &
	sleep 2
	"$(SDK)/bin/monkeydo" "$(APP).prg" $(DEVICE)

clean:
	rm -rf bin
