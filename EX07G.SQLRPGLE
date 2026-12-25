**FREE
Ctl-Opt Main(EX07G) option(*NODEBUGIO:*SRCSTMT);
ctl-opt DFTACTGRP(*NO) ;

dcl-f ex07d workstn sfile(datasfl:wrrn) ;

dcl-s wrrn packed(4:0) ;
dcl-s wid packed(2:0) ;
dcl-s wname char(25) ;
dcl-s wpageno packed(2:0) ;
dcl-s wrecperpage packed(3:0) ;
dcl-s wtotalrec packed(3:0) ;
dcl-s woffset packed(4:0) ;
dcl-s pageinfo char(5) ;
dcl-s eoffound ind ;

//Module level cursor declaration
exec sql
  declare sngpage cursor for
    select teachid, teachnam
    from mismlc/teacher
    order by teachid
    offset :woffset rows
    fetch next :wrecperpage rows only ;

//********************Main procedure.
Dcl-Proc EX07G;
  Dcl-Pi *N;
  End-Pi;

  wpageno = 1 ;
  wrecperpage = 4 ;

  write Headr ;
  write footr ;
  getTotalRecs() ;

  dou *IN03 = '1' ;
    clearsfl() ;
    loadsfl() ;
    displaysfl() ;

    if *in04 = '1' ;
      if (wpageno * wrecperpage) < wtotalrec ;
        wpageno += 1 ;
      endif ;
    elseif (*IN05 = '1') ;
      if wpageno > 1 ;
        wpageno -= 1 ;
      endif ;
    endif ;
  enddo ;

  exit() ;

End-Proc;

//********************Get total no.of records.
dcl-proc getTotalRecs ;
  dcl-pi *n ;
  end-pi;

  exec sql
    select count(*) into :wtotalrec
    from mismlc/teacher ;

end-proc;
//********************Clear Subfile
dcl-proc clearsfl;
  dcl-pi *n ;
  end-pi;

  *in32 = '1' ;
  wrrn = 0 ;
  write datactl ;
  *in32 = '0' ;

end-proc;
//********************Load Subfile
dcl-proc loadsfl;
  dcl-pi *n ;
  end-pi;

  woffset = (wpageno - 1) * wrecperpage ;

  exec sql
    close sngpage ;

  exec sql
    open sngpage ;

  if sqlcode <> 0 ;
    dsply 'Error in opening cursor' ;
  endif ;

  dou sqlcode <> 0 ;

    exec sql
      fetch sngpage into :wid,:wname ;

    if sqlcode = 0 ;
      did = wid ;
      dname = wname ;
      wrrn += 1 ;
      write datasfl ;
    endif ;

    if sqlcode = 100 ;
      eoffound = *on ;
    endif;
  enddo ;

  exec sql
    close sngpage ;

  if eoffound and wrrn < 9999 ;
    *in33 = '1' ;
  endif ;

  dmsg = %trim(%char(wpageno)) + '/' +
            %trim(%char((wtotalrec / wrecperpage) + 1));
end-proc;

//********************Display subfile
dcl-proc displaysfl;
  dcl-pi *n ;
  end-pi;

  *in30 = '1' ;
  *in31 = '1' ;

  if wrrn = 0 ;
    *in30 = '0' ;
  endif ;

  exfmt datactl ;

end-proc;
//********************Exit program.
dcl-proc exit;
  dcl-pi *n ;
  end-pi;

  close ex07d ;
  *INLR = *ON ;
  return ;

end-proc;







