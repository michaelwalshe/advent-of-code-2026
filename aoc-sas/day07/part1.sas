%let root = C:\Users\Michael.Walshe\source\personal\advent-of-code-2026\aoc-sas;

* Read file into input dataset;

filename inputtxt "&root./day07/input.txt";
data input;
    infile inputtxt truncover;
    input s $1024.;
run;

* Test data;
data input_s;
    infile datalines truncover;
    input s $1024.;
    datalines;
A is at 10606,13707
B is +17,-161 from A
C is -91,+60 from D
E is at 10379,13888
G is +0,-0 from H
SHOVEL is between F and C
F is at 9960,13817
D is between E and B
;
run;

%macro compute(input);
    * Parse each line into a constraint row;
    data constraints;
        length var source right left type $ 8 row x y 8;
        keep row var source right left type x y;
        set &input.;
        * a name can have several constraints, so key each row by line number;
        row = _n_;
        var = scan(s, 1);

        posn_rx = prxparse('/([+-]?\d+),([+-]?\d+)/');

        if prxmatch(posn_rx, s) then do;
            x = input(prxposn(posn_rx, 1, s), 32.);
            y = input(prxposn(posn_rx, 2, s), 32.);
        end;

        if find(s, ' at ') then
            type = 'fixed';

        if find(s, ' from ') then do;
            source = scan(s, -1);
            type = 'offset';
        end;

        if find(s, ' between ') then do;
            right = scan(s, -1);
            left = scan(s, -3);
            type = 'between';
        end;
    run;

    * Solve the system for every position;
    proc optmodel;
        set <num> ROWS;
        str node{ROWS}, kind{ROWS}, source{ROWS}, right{ROWS}, left{ROWS};
        num fx{ROWS}, fy{ROWS};

        /* Read constraints data into params, one entry per input line */
        read data constraints into ROWS=[row] node=var kind=type source right left fx=x fy=y;

        /* Names referenced by other rows may have no row of their own (e.g. a
           "from H" where H is never defined), so index the unknowns over every name */
        set <str> ALL = setof{r in ROWS} node[r]
            union setof{r in ROWS: source[r] ne ''} source[r]
            union setof{r in ROWS: left[r]   ne ''} left[r]
            union setof{r in ROWS: right[r]  ne ''} right[r];

        var px{ALL}, py{ALL};

        con c_fixed_x{r in ROWS: kind[r] = 'fixed'}: px[node[r]] = fx[r];
        con c_fixed_y{r in ROWS: kind[r] = 'fixed'}: py[node[r]] = fy[r];

        /* "X is dx,dy from Y": X = Y + (dx,dy) */
        con c_offset_x{r in ROWS: kind[r] = 'offset'}: px[node[r]] = px[source[r]] + fx[r];
        con c_offset_y{r in ROWS: kind[r] = 'offset'}: py[node[r]] = py[source[r]] + fy[r];

        /* "X is between L and R": X is the midpoint */
        con c_between_x{r in ROWS: kind[r] = 'between'}: px[node[r]] = (px[left[r]] + px[right[r]]) / 2;
        con c_between_y{r in ROWS: kind[r] = 'between'}: py[node[r]] = (py[left[r]] + py[right[r]]) / 2;

        min z = 0;
        solve with lp;
        print _solution_status_;

        create data shovel from px=px['SHOVEL'] py=py['SHOVEL'];
    quit;

    * Pull SHOVEL position into the result macro variable;
    data _null_;
        set shovel;
        call symputx('result', catx(',', round(px), round(py)), 'g');
    run;

    %*let result = %get(out, total);
%mend compute;


* Test on small input;
%compute(input_s);
%assert(iftrue=%nrstr(&result.)=%nrstr(10185,13797));

* Compute full result;
%compute(input);
%put &=result.;
