KVER ?= $(shell uname -r)
KSRC ?= /lib/modules/$(KVER)/build

.PHONY: all clean

all:
	$(MAKE) -C drm KVER="$(KVER)" KDIR="$(KSRC)"

clean:
	$(MAKE) -C drm KVER="$(KVER)" KDIR="$(KSRC)" clean
