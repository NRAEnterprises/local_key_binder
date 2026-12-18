.PHONY: build install clean

build:
	ponyc --bin-name gen_keys -o build .

install: build
	./install.sh

clean:
	rm -rf build
