**FREE
Ctl-Opt Main(SQLEX04) option(*nodebugio:*srcstmt);

Dcl-Proc SQLEX04 ;
  Dcl-Pi *N;
  End-Pi;

  dcl-s name char(25) inz(*blanks) ;

  exec sql
    whenever sqlerror go to end ;

  exec sql
    whenever sqlwarning go to end ;

  exec sql
    whenever not found go to end ;

  exec sql
    select teachnam into :name where teachid = 1 ;

// this wont work in fully free format as the go to and tag not allowed.

End-Proc;
