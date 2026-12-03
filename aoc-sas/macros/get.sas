/* Get first obs of a variable from a dataset */
%macro get(ds, var);
    %global __outvar;
    %let rc = %sysfunc(dosubl(%nrstr(
        data _null_;
            set &ds.(obs=1);
            call symputx("__outvar", &var.,"G");
        run;
    )));
    &__outvar.
%mend get;
