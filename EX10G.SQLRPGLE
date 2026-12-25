**FREE
Ctl-Opt Main(EX10G) option(*NODEBUGIO:*SRCSTMT) DFTACTGRP(*NO);

//----------------------------File declaration

  dcl-f ex10d workstn sfile(datasfl:wrrn) ;

//----------------------------Variables declaration
  dcl-s wrrn packed(4:0) ;
  dcl-s wid packed(2:0);
  dcl-s wname char(25);
  dcl-s wtotrcds packed(3:0) ;
  dcl-s woption char(1) ;
  dcl-s wsearch varchar(25) ;
  dcl-s wendoffile ind inz(*off) ;

//----------------------------Global Cursor

  exec sql
  declare teacher_csr cursor for
  select teachid, teachnam from
  mismlc/teacher
  where teachnam like :wsearch
  order by teachid ;

Dcl-Proc EX10G;
  Dcl-Pi *N;
  End-Pi;

  initialize() ;
  write headr ;
  write footr ;
  getRecordCount() ;

  dou *In03 = *on ;

    clearsfl() ;
    loadsfl() ;
    displaysfl() ;

  enddo ;

  exit() ;

End-Proc;

//----------------------------initialize
dcl-proc initialize;
  dcl-pi *n ;
  end-pi;

  *in03 = *off ;
  *in07 = *off ;
  wtotrcds = 0 ;
  wsearch = *blanks ;

end-proc;

//----------------------------Get Records count
dcl-proc getRecordCount;
  dcl-pi *n ;
  end-pi;

  exec sql
    select count(*) into :wtotrcds
    from mismlc/teacher;

end-proc;

//----------------------------clear subfile
dcl-proc clearsfl;
  dcl-pi *n ;
  end-pi;

  *in32 = *on ;
  wrrn = 0 ;
  write datactl ;
  *in32 = *off ;

end-proc;

//---------------------------- load subfile
dcl-proc loadsfl;
  dcl-pi *n ;
  end-pi;

  if dsearch = '' ;
    wsearch = '%' ;
  else ;
    wsearch = '%' + %trim(DSEARCH) + '%';
  endif ;

  exec sql
    open teacher_csr ;

  dou sqlcode <> 0 ;

    exec sql
      fetch teacher_csr into :wid,:wname ;

    if sqlcode = 100 ;
      wendoffile = *on ;
    endif ;

    if sqlcode = 0 ;
      did = wid ;
      dname = wname ;
      wrrn += 1 ;
      write datasfl ;
    endif;
  enddo ;

  exec sql
    close teacher_csr ;

  if wendoffile = *on and wrrn > 0 ;
    *in33 = *on ;
  endif ;

end-proc;

//---------------------------- display subfile
dcl-proc displaysfl;
  dcl-pi *n ;
  end-pi;

  *in30 = *on ;
  *in31 =*On ;

  if wrrn = 0 ;
    *in30 = *off ;
  endif ;

  exfmt datactl ;

end-proc;

//----------------filter the records wtih search parm.
dcl-proc exit ;
  dcl-pi *n ;
  end-pi;

  close ex10d ;
  *inlr = *on ;
  return ;

end-proc;



