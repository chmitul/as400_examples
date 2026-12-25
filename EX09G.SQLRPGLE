**FREE
Ctl-Opt Main(EX09G) option(*nodebugio:*srcstmt) dftactgrp(*no);

//---------------- File declaration
dcl-f ex09d workstn sfile(datasfl:wrrn) ;

//---------------- Variable declaration
dcl-s wid packed(2:0) ;
dcl-s wname char(25);
dcl-s wnumrcds packed(2:0) ;
dcl-s woption char(1) ;
dcl-s wendoffile ind inz(*off) ;
dcl-s wrrn packed(4:0) ;

//---------------- global cursor
exec sql
  declare teacher_csr cursor for
    select teachid, teachnam
    from mismlc/teacher
    order by teachid ;

//---------------- Main procedure
Dcl-Proc EX09G;
  Dcl-Pi *N;
  End-Pi;

  initialize() ;
  write headr ;
  write footr ;
  getTotalRcds() ;

  dow *IN03 = *off ;

    clearsfl();
    loadsfl() ;
    displaysfl() ;

    if *In07 = '1' ;
      processSelection() ;
    endif ;

  enddo ;

  exit() ;

End-Proc;

//---------------- Basic initialization
dcl-proc initialize;
  dcl-pi *n ;
  end-pi;

  *in03 = *off ;
  *In07 = *off ;

end-proc;

//---------------- Get total no.of records
dcl-proc getTotalRcds;
  dcl-pi *n ;
  end-pi;

  exec sql
    select count(*) into :wnumrcds
    from mismlc/teacher ;

end-proc;

//---------------- clear subfile
dcl-proc clearsfl;
  dcl-pi *n ;
  end-pi;

  *In32 = *on ;
  wrrn = 0 ;
  write datactl ;
  *in32 = *off ;

end-proc;

//---------------- Load the subfile.
dcl-proc loadsfl;
  dcl-pi *n ;
  end-pi;

  exec sql
    open teacher_csr ;

  if sqlcode <> 0 ;
    dmsg = 'Error while opening the cursor' ;
    return ;
  endif ;

  dou sqlcode <> 0 ;

    exec sql
      fetch teacher_csr into :wid,:wname ;

    if sqlcode = 100 ;
      wendoffile = *on ;
    endif ;

    if sqlcode = 0 ;
      did = wid ;
      dname = wname ;
      dop = *blanks ;
      wrrn = wrrn + 1 ;
      write datasfl ;
    endif ;

    enddo ;

    exec sql
    close teacher_csr ;

    if wendoffile = *on and wrrn > 0 ;
      *in33 = *on ;
    endif ;

end-proc;

//---------------- display subfile

dcl-proc displaysfl;
  dcl-pi *n ;
  end-pi;

  *in40 = *off ;
  *in30 = *on ;
  *in31 = *on ;

  if wrrn = 0 ;
    *in30 = *off ;
    *in31 = *off ;
  endif ;

  exfmt DATACTL ;

end-proc;

dcl-proc processSelection;
  dcl-pi *n ;
  end-pi;

  readc datasfl ;

   dow not %eof(ex09d) ;

    woption = dop ;

    select ;

      when woption = '2' ;
       exec sql
        update mismlc/teacher
        set teachnam = :DNAME
        where teachid =  :did ;
        dmsg = 'User id is updated'  ;

      when woption = '4';
        exec sql
        delete mismlc/teacher
        where teachid = :did ;
        if sqlcode = 0 ;
          dmsg = 'Record is deleted';
        else ;
          dmsg = 'Error in deleting the record' ;
        endif ;

      when woption = '5' ;
        dmsg = 'User selected.' ;

    endsl ;

    readc datasfl ;

  enddo ;

end-proc;

dcl-proc exit;
  dcl-pi *n ;
  end-pi;

  close ex09d ;
  *inlr = *on ;
  return ;

end-proc;
