%let root = C:\Users\Michael.Walshe\source\personal\advent-of-code-2026\aoc-sas;

* Read file into input dataset;
filename inputtxt "&root./day03/input.txt";
data input;
    infile inputtxt;
    length x $32767;
    input x;
run;

* Test data;
data input_s;
    infile datalines;
    length x $32767;
    input x;

    datalines;
..#....
....#..
.#....#
...#...
#....#.
..#....
....#..
;
run;



%macro compute(input);
    %global result;
    
    data _null_;
        set &input (obs = 1) nobs=nobs;
        call symputx("nrow", nobs);
        call symputx("ncol", length(x));
    run;

    data parsed;
        set &input.;
        array c {&ncol} $1;

        do i = 1 to dim(c);
            c[i] = char(x, i);
        end;

        drop x i;
    run;

    data squares;
        if _N_ = 0 then
            set parsed;
        array c {&ncol} $1 _character_;

        _dsid = open('work.parsed', 'i');
        call set(_dsid);

        n_squares = 0;

        * Main loop through square;
        do j=1 to (&nrow - 1);
            * Fill variables with values at this row;
            rc = fetchobs(_dsid, j);
            do i=1 to (&ncol. - 1);

                * Mark current position;
                curr_i = i;
                curr_j = j;

                * Check top left corner of square;
                if c[curr_i] ne '#' then
                    continue;

                * Have first corner, now make knight moves to check
                rest of the square, incrementally increasing our i/j
                and then checking if we hit a corner.
                ;
                do d_y = 0 to (&nrow. - j);
                    do d_x = 1 to (&ncol. - i);
                        * Increment position, fetch values, check and either cleanup or continue;
                        %macro check_corner();
                            rc = fetchobs(_dsid, curr_j);
                            if (rc ne 0) then
                                goto cleanup;
                            if not (1 le curr_i le dim(c)) then
                                goto cleanup;
                            if c[curr_i] ne '#' then
                                goto cleanup;
                        %mend check_corner;

                        curr_j = j + d_y;
                        curr_i = i + d_x;
                        %check_corner;

                        curr_j = curr_j + d_x;
                        curr_i = curr_i - d_y;
                        %check_corner;
                        
                        curr_j = curr_j - d_y;
                        curr_i = curr_i - d_x;
                        %check_corner;
                        
                        n_squares + 1;

                        * Reset to previous row;
                        cleanup:
                            rc = fetchobs(_dsid, j);
                    end;
                end;
            end;
        end;
    run;

    %let result = %get(squares, n_squares);
%mend compute;


* Test on small input;
%compute(input_s);
%assert(iftrue=&result.=6);

* Compute full result;
%compute(input);
%put NOTE: &=result.;
