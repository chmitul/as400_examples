**FREE
Ctl-Opt Main(IFSEX06G) option(*nodebugio:*srcstmt) dftactgrp(*no);

dcl-s wfilepath varchar(256);
dcl-s wobjtype varchar(10) ;
dcl-s werrno int(10) ;

dcl-c wfilename 'testifs.txt' ;

Dcl-Proc IFSEX06G;
  Dcl-Pi *N;
  End-Pi;

  initialize() ;
  if objectexists() ;
    deleteobject() ;
  endif ;
  exit() ;

End-Proc;

dcl-proc initialize;
  dcl-pi *n ;
  end-pi;

  wfilepath = '/home/MICHAWDA/' + wfilename ;

end-proc;

dcl-proc objectexists;
  dcl-pi *n ind;
  end-pi;

  exec sql
    select object_type into :wobjtype
    from table(qsys2.ifs_object_statistics(:wfilepath))
    fetch first 1 row only ;

  if sqlcode = 0 ;
    dsply 'File found in the location' ;
    return '1' ;
  else;
    dsply 'File not found or some error' ;
    return '0' ;
  endif ;

end-proc;

dcl-proc deleteobject;
  dcl-pi *n ;
  end-pi;

  exec sql
    values systools.ifs_unlink(:wfilepath)
    into :werrno ;

  if sqlcode = 0 ;
    dsply 'file found and deleted' ;
  elseif sqlcode = 100 ;
    dsply 'File not found to delete' ;
  else ;
    dsply 'Some error occurred' ;
  endif ;

end-proc;

dcl-proc exit;
  dcl-pi *n ;
  end-pi;

  *inlr = *on ;
  return ;

end-proc;


