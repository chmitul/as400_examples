**FREE
Ctl-Opt Main(EX08G) option(*NODEBUGIO:*SRCSTMT) DFTACTGRP(*NO);

dcl-f ex08d workstn sfile(datasfl:wrrn) ;

dcl-s wrrn packed(4:0) ;
dcl-s wrrn2 packed(4:0) ;
dcl-s wid packed(2:0) ;
dcl-s wname char(25) ;
dcl-s wtotalrcds packed(4:0);
dcl-s wendoffile ind inz(*off) ;

exec sql
  declare inline_csr cursor for
    select teachid, teachnam
    from mismlc/teacher
    order by teachid ;

Dcl-Proc EX08G;
  Dcl-Pi *N;
  End-Pi;

  initialize() ;
  write headr ;
  write footr ;
  gettotalrcds() ;

  dow *in03 = *off ;
    *in07 = *off;
    clearsfl() ;
    loadsfl() ;
    displaysfl() ;

    If *in07 = *On ;
      updatesfl() ;
    endif ;
  enddo ;

  exit() ;

End-Proc;

dcl-proc initialize;
  dcl-pi *n ;
  end-pi;

  wendoffile = *off ;
  *in03 = *off;

end-proc;


dcl-proc getTotalRcds;
  dcl-pi *n ;
  end-pi;

  exec sql
    select count(*) into :wtotalrcds from mismlc/teacher ;

end-proc;

dcl-proc clearsfl;
  dcl-pi *n ;
  end-pi;

  *in32 = *on ;
  wrrn = 0 ;
  write datactl ;
  *in32 = *off ;

end-proc;

dcl-proc loadsfl;
  dcl-pi *n ;
  end-pi;

   exec sql
      open inline_csr ;

    if sqlcode <> 0 ;
      dsply 'Error in opening the cursor' ;
      return ;
    endif ;

    dou sqlcode <> 0 ;
      exec sql
        fetch inline_csr into :wid, :wname ;

      if sqlcode = 100 ;
        wendoffile = *on ;
      endif ;

      if sqlcode = 0 ;
        did = wid ;
        dname = wname ;
        wrrn += 1 ;
        wrrn2 = wrrn ;
        write datasfl ;
      endif ;
    enddo ;

    exec sql
      close inline_csr ;

    if wendoffile = *on and wrrn > 0 ;
      *in33 = *ON ;
    endif ;

end-proc;

dcl-proc displaysfl;
  dcl-pi *n ;
  end-pi;

  *in30 = *on ;
  *in31 = *on ;

  if wrrn = 0 ;
   *in30 = *off ;
   *in31 = *Off;
  endif ;

  EXFMT datactl ;

end-proc;

dcl-proc updatesfl;
  dcl-pi *n ;
  end-pi;

    Readc DATAsfl;

    dow not %eof(EX08D);

      exec sql
        update mismlc/teacher
        set teachnam = :DNAME
        where teachid = :did ;

      if sqlcode = 0 ;
        Dsply 'Row updated';
      else ;
        Dsply 'Error updating row ';
      endif;

      readc datasfl ;

    enddo ;

    dsply 'All records are successfully updated.' ;

end-proc;

dcl-proc exit;
  dcl-pi *n ;
  end-pi;

  close EX08D ;
  *inlr = *on ;
  return ;

end-proc;
