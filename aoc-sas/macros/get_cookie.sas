%macro get_cookie();
    %* Read the session cookie from &root./.env and return it as text,
       so it can be used inline, e.g. headers "Cookie"="%get_cookie()";
    %local rc;
    %global __cookie;
    %let __cookie=;

    %let rc= %sysfunc(dosubl(%nrstr(
        data _null_;
            infile "&root./.env" lrecl=32767 truncover;
            input;
            call symputx('__cookie', strip(_infile_), 'g');
            stop;
        run;
    )));

    %if &rc. ne 0 or %length(%superq(__cookie))=0 %then %do;
        %put %str(E)RROR: Could not read cookie from &root./.env;
    %end;

    %superq(__cookie)

%mend get_cookie;
