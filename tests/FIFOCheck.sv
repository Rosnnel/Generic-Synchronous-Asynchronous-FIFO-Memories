`timescale 1ns / 1ps
// SPDX-License-Identifier: CERN-OHL-S-2.0
// Diseno y desarrollo docente: Eng. Rosnnel Moncada.
// Uso academico con atribucion: conservar este reconocimiento.
// Si se modifica, identificar los cambios y su responsable.
module FIFOCheck #(parameter Async=1, Depth=8, Width=8, ReadHalf=7);
    reg WRclk=0, OtherClock=0, reset=1, WRreq=0, RDreq=0;
    wire RDclk = Async ? OtherClock : WRclk;
    wire Full, Empty;
    reg [Width-1:0] DataIn;
    wire [Width-1:0] DataOut;
    reg [Width-1:0] Held;
    integer i,j;

    always #5 WRclk = ~WRclk;
    always #(ReadHalf) OtherClock = ~OtherClock;

    generate
        if(Async)
        begin : SeparateClocks
            AFIFO #(.Width(Width),.Depth(Depth)) DUT
                (reset,WRclk,RDclk,WRreq,RDreq,DataIn,DataOut,Full,Empty);
        end
        else
        begin : CommonClock
            SFIFO #(.Width(Width),.Depth(Depth)) DUT
                (WRclk,reset,DataIn,RDreq,WRreq,DataOut,Full,Empty);
        end
    endgenerate

    task push;
        input [Width-1:0] value;
        begin
            @(negedge WRclk);
            while(Full === 1) @(negedge WRclk);
            if(Full !== 0) $fatal(1,"full unknown");
            WRreq=1; DataIn=value;
            @(negedge WRclk);
            WRreq=0;
        end
    endtask
    task pop;
        input [Width-1:0] expected;
        begin
            @(negedge RDclk);
            while(Empty === 1) @(negedge RDclk);
            if(Empty !== 0) $fatal(1,"empty unknown");
            RDreq=1;
            @(negedge RDclk);
            RDreq=0;
            if(DataOut !== expected)
                $fatal(1,"read %h expected %h",DataOut,expected);
        end
    endtask

    initial
    begin
        #3000000;
        $fatal(1,"timeout");
    end

    initial
    begin
        repeat(4) @(negedge WRclk);
        reset=0;
        if(Empty !== 1 || Full !== 0) $fatal(1,"reset");
        for(i=0;i<Depth;i=i+1) push(i+11);
        if(Full !== 1) $fatal(1,"capacity");
        // La escritura adicional no debe sobrescribir la primera palabra.
        DataIn=~DataIn; WRreq=1;
        @(negedge WRclk);
        WRreq=0;
        if(Full !== 1) $fatal(1,"overflow");
        for(i=0;i<Depth;i=i+1) pop(i+11);
        if(Empty !== 1) $fatal(1,"drain");
        Held=DataOut; RDreq=1;
        @(negedge RDclk);
        RDreq=0;
        if(Empty !== 1 || DataOut !== Held) $fatal(1,"underflow");
        // Se reinicia con datos pendientes, luego se cruzan varias vueltas.
        push(17);
        reset=1;
        repeat(3) @(negedge WRclk);
        if(Empty !== 1 || Full !== 0) $fatal(1,"restart");
        reset=0;
        fork
            for(i=0;i<Depth*5;i=i+1) push(17*i+3);
            for(j=0;j<Depth*5;j=j+1) pop(17*j+3);
        join
        repeat(4) @(negedge WRclk);
        if(Empty !== 1 || Full !== 0) $fatal(1,"final flags");
        $display("PASS async=%0d depth=%0d width=%0d read_half=%0d words=%0d",
            Async,Depth,Width,ReadHalf,Depth*6);
        $finish;
    end
endmodule
