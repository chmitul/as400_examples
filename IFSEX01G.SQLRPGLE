**FREE
Ctl-Opt Main(IFSEX01G);

dcl-s wfilepath varchar(256);
dcl-s wfilecontent varchar(1024) ;
dcl-s wfileexists ind ;
dcl-s wobjtype varchar(10) ;
dcl-c wfilename 'sample.txt' ;

Dcl-Proc IFSEX01G;
  Dcl-Pi *N;
  End-Pi;

  wfilepath = '/home/MICHAWDA/' + wfilename ;
  //---------- check if the file already exists.

  exec sql
    select Object_Type into :wobjtype
    from Table(Qsys2.Ifs_object_Statistics(:wfilepath))
    fetch first 1 row only ;

  if sqlcode = 0 ;
    dsply 'ERROR: File already exists' ;
    *INLR = *ON ;
    return ;
  elseif sqlcode = 100 ;

    wfilecontent = 'Hello from RPGLE!' + X'0A' +
                  'This is a simple text file.' + X'0A' +
                  'Written to IFS at ';
    exec sql
      call Qsys2.Ifs_Write(:wfilepath, :wfilecontent);

    if sqlcode = 0 ;
      Dsply 'File created successfully' ;
    else;
      Dsply 'Error in writing the content into file' ;
    endif ;
  endif;

  *inlr = *on ;
  return ;

End-Proc;
