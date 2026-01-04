run:
	swift run Compiler-Swift $(ARGS)
build:
	rm -rf ./9ss
	swift build -c release
	cp /Users/kyosuke/Compiler-Swift/.build/release/Compiler-Swift ./9ss

gen:
	./9ss $(ARGS) > tmp.s

test:
	make build
	./test.sh

.PHONY: test build
