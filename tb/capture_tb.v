`timescale 1ns / 1ps
module capture_tb;
    reg [0:0] reset;
    reg [0:0] window;
    reg [9:0] frame;
    reg [2:0] group;
    reg [11:0] start_tick;
    reg [11:0] stop_tick;
    reg [3:0] window_revision;
    reg [0:0] revoke;
    reg [0:0] req;
    reg [7:0] ticket;
    reg [0:0] dark;
    reg [7:0] group_mask;
    reg [4:0] min_light;
    reg [9:0] last_frame;
    reg [0:0] photo;
    reg [0:0] take;
    reg [0:0] prefer_dark;
    reg [0:0] row_reset;
    reg [0:0] row_window;
    reg [9:0] row_frame;
    reg [2:0] row_group;
    reg [11:0] row_start_tick;
    reg [11:0] row_stop_tick;
    reg [3:0] row_window_revision;
    reg [0:0] row_revoke;
    reg [0:0] row_req;
    reg [7:0] row_ticket;
    reg [0:0] row_dark;
    reg [7:0] row_group_mask;
    reg [4:0] row_min_light;
    reg [9:0] row_last_frame;
    reg [0:0] row_photo;
    reg [0:0] row_take;
    reg [0:0] row_prefer_dark;

    reg clk = 0;
    always #10 clk = ~clk;
    reg [1023:0] input_path;
    reg [1023:0] wave_path;
    integer trace;
    integer read_fields;
    integer timestamp_ns;
    integer previous_ns;
    integer rows;

    always @(window or frame or group or start_tick or stop_tick or window_revision or revoke) begin
        #0.001;
        $display("raw group=0 ns=%0d window=%0d frame=%0d group=%0d start_tick=%0d stop_tick=%0d window_revision=%0d revoke=%0d", $time, window, frame, group, start_tick, stop_tick, window_revision, revoke);
    end
    always @(req or ticket or dark or group_mask) begin
        #0.001;
        $display("raw group=1 ns=%0d req=%0d ticket=%0d dark=%0d group_mask=%0d", $time, req, ticket, dark, group_mask);
    end
    always @(photo or take) begin
        #0.001;
        $display("raw group=2 ns=%0d photo=%0d take=%0d", $time, photo, take);
    end

    initial begin
        reset = 0;
        window = 0;
        frame = 0;
        group = 0;
        start_tick = 0;
        stop_tick = 0;
        window_revision = 0;
        revoke = 0;
        req = 0;
        ticket = 0;
        dark = 0;
        group_mask = 0;
        min_light = 0;
        last_frame = 0;
        photo = 0;
        take = 0;
        prefer_dark = 0;
        rows = 0;
        previous_ns = 0;
        if (!$value$plusargs("input=%s", input_path) || !$value$plusargs("wave=%s", wave_path))
            $finish_and_return(2);
        trace = $fopen(input_path, "r");
        if (trace == 0)
            $finish_and_return(3);
        $dumpfile(wave_path);
        $dumpvars(0, capture_tb);
        while (!$feof(trace)) begin
            read_fields = $fscanf(trace, "%d %h %h %h %h %h %h %h %h %h %h %h %h %h %h %h %h %h", timestamp_ns,
                       row_reset,
                       row_window,
                       row_frame,
                       row_group,
                       row_start_tick,
                       row_stop_tick,
                       row_window_revision,
                       row_revoke,
                       row_req,
                       row_ticket,
                       row_dark,
                       row_group_mask,
                       row_min_light,
                       row_last_frame,
                       row_photo,
                       row_take,
                       row_prefer_dark);
            if (read_fields == 18) begin
                if (timestamp_ns < previous_ns)
                    $finish_and_return(4);
                #(timestamp_ns - previous_ns);
                previous_ns = timestamp_ns;
            reset = row_reset;
            window = row_window;
            frame = row_frame;
            group = row_group;
            start_tick = row_start_tick;
            stop_tick = row_stop_tick;
            window_revision = row_window_revision;
            revoke = row_revoke;
            req = row_req;
            ticket = row_ticket;
            dark = row_dark;
            group_mask = row_group_mask;
            min_light = row_min_light;
            last_frame = row_last_frame;
            photo = row_photo;
            take = row_take;
            prefer_dark = row_prefer_dark;
                rows = rows + 1;
            end else if (!$feof(trace))
                $finish_and_return(5);
        end
        $fclose(trace);
        if (rows == 0)
            $finish_and_return(6);
        #40;
        $display("capture_rows=%0d last_input_ns=%0d", rows, previous_ns);
        $finish;
    end
endmodule
