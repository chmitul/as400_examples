**FREE
Ctl-Opt Main(IFSEX02G) option(*nodebugio:*srcstmt);

dcl-s wfilepath varchar(256) ;
dcl-s wfilecontent varchar(1024) ;
dcl-s wobjtype varchar(10) ;
dcl-s wfilesize int(10) ;
dcl-c wfilename 'sample.txt' ;
dcl-s wdisplayline varchar(52) ;


Dcl-Proc IFSEX02G;
  Dcl-Pi *N;
  End-Pi;

  //--------- check if the file exists.

  wfilepath = '/home/MICHAWDA/' + wfilename ;

  exec sql
    select object_type into :wobjtype
    from Table(Qsys2.ifs_object_statistics(:wfilepath))
    fetch first 1 row only ;

  if sqlcode = 100 ;
    dsply 'Object does not exist' ;
    *inlr = *on ;
    return ;
  elseif sqlcode <> 0 ;
    dsply 'Unexpected error' ;
    *inlr = *on ;
    return ;
  endif ;

  //Read the entire file and store in a variable.

  exec sql
    select line into :wfilecontent
    from table(qsys2.ifs_read(:wfilepath))
    fetch first 1 row only ;

  if sqlcode = 0 ;
    dsply 'File is present in location  ';
    dsply '-----File content------' ;
    wdisplayline = %subst(wfilecontent:1:52) ;
    dsply wdisplayline ;
  endif ;

  *inlr = *on ;
  return ;

End-Proc;
