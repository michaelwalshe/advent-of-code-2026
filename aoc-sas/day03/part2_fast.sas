* part 2 was a bit slow with repeatedly fetchobs (even if loaded into memory) - seems SAS isnt built for that.
  instead parse it all into a grid initially, plus arrays of where hashes are found. Then iterate through
  all possible pairs of corners;

%let root = C:\Users\Michael.Walshe\source\personal\advent-of-code-2026\aoc-sas;

* Read file into input dataset;
filename inputtxt "&root./day03/input.txt";
data input;
    infile inputtxt;
    length x $200;
    input x;
run;

* Test data;
data input_s;
    infile datalines;
    length x $200;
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
        set &input. (obs = 1) nobs=nobs;
        call symputx("nrow", nobs);
        call symputx("ncol", length(x));
    run;

    data squares;
        * Grid as 0/1 flags, plus the row and column of every # cell;
        array grid {&nrow., &ncol.} _temporary_;
        array hash_row {%eval(&nrow. * &ncol.)} _temporary_;
        array hash_col {%eval(&nrow. * &ncol.)} _temporary_;

        * Load the whole grid in one iteration of the step;
        do until (eof);
            set &input. end=eof;
            row + 1;
            do col = 1 to &ncol.;
                grid[row, col] = (char(x, col) = '#');
                if grid[row, col] then do;
                    n_hash + 1;
                    hash_row[n_hash] = row;
                    hash_col[n_hash] = col;
                end;
            end;
        end;

        n_squares = 0;

        * Treat each pair of # cells (p, q) as one edge of a square. Only
          keep edges with d_x >= 1 and d_y >= 0: every square has exactly one
          edge like this, so each square is counted once;
        do p = 1 to n_hash;
            do q = 1 to n_hash;
                d_x = hash_col[q] - hash_col[p];
                d_y = hash_row[q] - hash_row[p];
                if d_x < 1 or d_y < 0 then
                    continue;

                * Other two corners: rotate the edge 90 degrees from q and p.
                  Only the lowest row and leftmost column can leave the grid;
                row_3 = hash_row[q] + d_x;
                col_3 = hash_col[q] - d_y;
                row_4 = hash_row[p] + d_x;
                col_4 = hash_col[p] - d_y;
                if row_3 > &nrow. or col_4 < 1 then
                    continue;

                if grid[row_3, col_3] and grid[row_4, col_4] then
                    n_squares + 1;
            end;
        end;

        output;
        stop;
        keep n_squares;
    run;

    %let result = %get(squares, n_squares);
%mend compute;


* Test on small input;
%compute(input_s);
%assert(iftrue=&result.=6);

* Compute full result;
%compute(input);
%put NOTE: &=result.;
