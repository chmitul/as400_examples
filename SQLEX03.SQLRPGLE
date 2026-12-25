**FREE
Ctl-Opt Main(SQLEX03) option(*nodebugio:*srcstmt);

// This is an example for HOST VARIABLE :Variable

Dcl-Proc SQLEX03 ;
  Dcl-Pi *N;
  End-Pi;

  dcl-s var packed(2:0) inz(5) ;

  exec sql
    delete from mismlc.teacher where teachid = :var ;

End-Proc;
