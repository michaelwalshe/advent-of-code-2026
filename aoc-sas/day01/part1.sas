%let root = C:\Users\Michael.Walshe\source\personal\advent-of-code-2026\aoc-sas;

* Read file into input dataset;

filename inputtxt "&root./day01/input.txt";
data input;
    infile inputtxt dsd;
    input x;
run;

* Test data;
data input_s;
    infile datalines dsd;
    input x;
    datalines;
57
57
55
57
76
78
57
45
43
78
43
76
43
78
57
45
57
76
43
43
76
;
run;

%macro compute(input);

    proc means data=&input. noprint nway;
        class x;
        output out=out;
    run;

    proc sort data=out;
        by descending _FREQ_ ;
    run;

    data out;
        set out (obs = 3) end=eof;
        retain total 1;

        total = total * x;

        if eof then output;
    run;

    %let result = %get(out, total);
%mend compute;

* Test on small input;
%compute(input_s);

%assert(iftrue=&result.=186276);

* Compute full result;
%compute(input);
%put &=result.;
