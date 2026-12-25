**FREE
Ctl-Opt Main(SQLEX02) option(*nodebugio:*srcstmt);

Dcl-Proc SQLEX02 ;
  Dcl-Pi *N;
  End-Pi;

  dcl-s prepstmt varchar(500) inz(*blanks) ;
  dcl-s num packed (2:0) inz(3);

  dow   (num < 5);

  prepstmt = 'Delete from mismlc/teacher where teachid = ' +
             %char(num) ;
  exec sql
    execute immediate :prepstmt ;

  num += 1 ;

  enddo ;

End-Proc;
