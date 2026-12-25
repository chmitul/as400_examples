**FREE
Ctl-Opt Main(EX06G) option(*nodebugio:*srcstmt);
ctl-opt dftactgrp(*NO) ;

dcl-f ex06d workstn sfile(datar:wrrn);
dcl-s wrrn packed(4:0) ;
dcl-s wid packed(2:0) ;
dcl-s wname char(25) ;
dcl-s eofreached ind inz(*off);

Dcl-Proc EX06G;
  Dcl-Pi *N;
  End-Pi;

  clearsfl() ;
  loadsfl() ;
  displaysfl() ;
  exit() ;

End-Proc;

dcl-proc clearsfl ;

  *IN32 = *on ;
  wrrn = 0 ;
  write datactl ;
  *in32 = *off ;

end-proc ;

dcl-proc loadsfl;

    EXEC SQL
      DECLARE teach_csr CURSOR FOR
        SELECT * FROM mismlc/teacher ;

    EXEC SQL
      OPEN teach_csr;
    if sqlcode <> 0;
      dsply 'Error in opening Cursor, Ending program'  ;
    endif;

    EXEC SQL
      FETCH NEXT FROM teach_csr INTO :wid, :wname ;

    Dow sqlcode = 0;
        did = wid ;
        dname = wname ;
        wrrn += 1 ;
        write datar ;

      EXEC SQL
        FETCH NEXT FROM teach_csr INTO :wid,:wname;

      if sqlcode = 100 ;
        eofreached = *on ;
      endif ;

    ENDDO;

    EXEC SQL
      CLOSE teach_csr;

    if wrrn <= 9999 and eofreached = *on ;
      *in33 = '1' ;
    endif ;

end-proc;

dcl-proc displaysfl;

  *IN30 = *ON ;
  *in31 = *ON ;

  if wrrn = 0 ;
    *in30 = *OFF ;
  endif ;

  write headr ;
  write footr ;

  dou *in03 = *ON ;
    exfmt datactl ;
  enddo ;

end-proc;

dcl-proc exit;

  close EX06D ;
  *inlr = *on ;
  return ;

end-proc;

