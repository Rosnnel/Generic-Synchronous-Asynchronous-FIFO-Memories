.PHONY: test
test:
	@mkdir -p build
	@set -e; for cfg in "0 8 8 5" "0 512 16 5" "1 4 8 3" "1 8 16 7" "1 512 8 7" "1 1024 16 3"; do \
	    set -- $$cfg; \
	    iverilog -g2012 -s FIFOCheck -PFIFOCheck.Async=$$1 -PFIFOCheck.Depth=$$2 \
	        -PFIFOCheck.Width=$$3 -PFIFOCheck.ReadHalf=$$4 \
	        -o build/fifo AFIFO/*.v SFIFO/*.v tests/FIFOCheck.sv; \
	    vvp build/fifo; \
	done
