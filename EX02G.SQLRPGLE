**FREE
Ctl-Opt Main(EX02G) option(*nodebugio:*srcstmt);

dcl-f EX02D workstn;
dcl-s id packed(2:0) ;
dcl-s name char(25) ;

Dcl-Proc EX02G;
  Dcl-Pi *N;
  End-Pi;

  exec sql
    select * into :id,:name
    from mismlc/teacher
    where teachid = 3
    fetch first 1 row only;

  if sqlcode = 0 ;
    did = id ;
    dname = name ;
    exfmt EX02R ;
  else;
    dsply 'No record found to display' ;
  endif ;

  if *In03 = '1' ;
    close EX02D ;
    *inlr = *on ;
    return ;
  endif ;


End-Proc;
