all:
	true

clean:
	./make clean

install:
	./make install

install-full:
	./make install
	./make install-release

scripts:
	./make scripts

updateconf:
	./make updateconf

utils:
	./make utils

pot:
	./make pot

po:
	./make po
