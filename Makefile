run:
	swift run Compiler-Swift $(ARGS)

test:
	swift test

gen:
	@swift run Compiler-Swift $(ARGS) > tmp.s
	@echo "wrote tmp.s"
