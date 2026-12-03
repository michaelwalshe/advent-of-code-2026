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
#####
#####
#####
#####
#####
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

        * Main loop through all rows and cols, we only check down and right
        to avoid double counting, so dont need to check the last col or last
        row;
        do j=1 to (&nrow - 1);
            * Fill variables with values at this row;
            rc = fetchobs(_dsid, j);
            do i=1 to (&ncol. - 1);
                * Check top left corner of square;
                if c[i] ne '#' then
                    continue;

                * Have first corner, now check rest of the row for other corners;
                do i2 = i + 1 to &ncol.;
                    if c[i2] ne '#' then
                        continue;

                    * Have first two points of our square, check the rest
                    by filling LPDV with var values at this obs;
                    rc = fetchobs(_dsid, j + i2 - i);
                    * If invalid - skip;
                    if rc ne 0 then
                        continue;

                    if c[i] = '#' and c[i2] = '#' then
                        n_squares + 1;

                    * Now reset to previous row to keep checking;
                    rc = fetchobs(_dsid, j);
                end;
            end;
        end;
    run;

    %let result = %get(squares, n_squares);
%mend compute;


* Test on small input;
%compute(input_s);
%assert(iftrue=&result.=30);

* Compute full result;
%compute(input);
%put &=result.;
