.PHONY: run
main: 
	odin build .

run: main
	./asteroids-odin
