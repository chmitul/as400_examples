**FREE
Ctl-Opt Main(IFSEX03G) option(*nodebugio:*srcstmt);

dcl-s wfilepath varchar(256) ;
dcl-s wfilecontent varchar(1024) ;
dcl-s wobjtype varchar(10) ;
dcl-c cfilename 'sample.txt' ;
dcl-s wappendcontent varchar(500) ;

Dcl-Proc IFSEX03G;
  Dcl-Pi *N;
  End-Pi;

  wfilepath = '/home/MICHAWDA/' + cfilename ;
  // check if the file exists
  exec sql
  select object_type into :wobjtype
  from table(qsys2.ifs_object_statistics(:wfilepath))
  fetch first 1 row only ;

  if sqlcode = 0 ;
    dsply 'File found.' ;
  else ;
    dsply 'Error or File not found' ;
  endif;

  wappendcontent =  X'0A' +
                    'This is Appended content to the file' ;

  exec sql
    call qsys2.ifs_write(:wfilepath,:wappendcontent,0,'APPEND') ;

  if sqlcode = 0 ;
    dsply 'Data appended successfully' ;
  else ;
    dsply 'Error in data appending' ;
  endif;

  *inlr = *on ;
  return ;


End-Proc;
