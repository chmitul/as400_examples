**FREE
Ctl-Opt Main(SQLEX01) option(*nodebugio:*srcstmt);

Dcl-Proc SQLEX01;
  Dcl-Pi *N;
  End-Pi;

  dcl-s prepstmt char(500) inz(*blanks);
  dcl-s num zoned(1:0) inz(1) ;

  prepstmt = 'Delete from mismlc/teacher where teachid = ?' ;

  exec SQL
    prepare TeachDeleteStmt from :prepstmt ;

  dow   (num < 3);
    exec sql
      execute TeachDeleteStmt using :num ;
      num += 1 ;
  enddo;

End-Proc;
