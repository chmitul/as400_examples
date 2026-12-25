**FREE
Ctl-Opt Main(EX03G) option(*nodebugio:*srcstmt);

dcl-f EX03D workstn;

dcl-s wid packed(2:0) ;
dcl-s wname char(25) ;

Dcl-Proc EX03G;
  Dcl-Pi *N;
  End-Pi;

  exec sql
    select * into :wid,:wname
    from mismlc/teacher
    where teachid = 4
    fetch first 1 row only ;

  if sqlcode = 0 ;
    did = wid ;
    dname = wname ;
    write headr ;
    write footr ;
    exfmt datar ;
  else ;
    dsply 'Data not found for display' ;
  endif ;

  if *in03 = '1' ;
    close EX03D ;
    *inlr = *on ;
    return ;
  endif ;


End-Proc;
