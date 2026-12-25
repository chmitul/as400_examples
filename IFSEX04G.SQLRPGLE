**FREE
Ctl-Opt Main(IFSEX04G) option(*nodebugio:*srcstmt) dftactgrp(*NO);

dcl-s wfilepath varchar(256);
dcl-s wfilecontent varchar(1024) ;
dcl-s wobjtype varchar(10);
dcl-s wline varchar(256);
dcl-s wlinenumber int(10) ;
dcl-s wlinecount int(10) ;
dcl-s wdisplay varchar(52) ;

dcl-c cfilename 'sample.txt' ;

Dcl-Proc IFSEX04G;
  Dcl-Pi *N;
  End-Pi;

  initialize() ;
  if objectexists() ;
    readanddisplayData() ;
  endif ;
  exit() ;

end-Proc;

//-------------- basic initialization
dcl-proc initialize;
  dcl-pi *n ;
  end-pi;
  wfilepath = '/home/MICHAWDA/' + cfilename ;
end-proc;

//--------------Check if the object exists
dcl-proc objectexists ;
  dcl-pi *n ind;
  end-pi;

  exec sql
    select object_type into :wobjtype
    from table(qsys2.ifs_object_statistics(:wfilepath))
    fetch first 1 row only ;

  if sqlcode = 0 and wobjtype <> ' ';
    dsply 'Object found' ;
    return '1' ;
  else ;
    dsply 'Error or object not found' ;
    return '0' ;
  endif;

end-proc;

//------------------- Read and process the data.
dcl-proc readanddisplaydata;
  dcl-pi *n ;
  end-pi;

  EXEC SQL
    DECLARE ifs_cursor CURSOR FOR
      select line_number,cast(line as varchar(256))
      from table(qsys2.ifs_read(:wfilepath))
      order by line_number ;

  EXEC SQL
    OPEN ifs_cursor;

  if sqlcode <> 0;
    dsply 'Cursor open failed, some issue' ;
  endif;

  Dow sqlcode = 0;

    EXEC SQL
      FETCH NEXT FROM ifs_cursor INTO :wlinenumber,:wline ;

    if sqlcode <> 0 ;
      leave ;
    endif ;

    wlinecount += 1 ;
    wdisplay = 'line' + %char(wlinenumber) + ':' + wline ;
    dsply wdisplay ;

  ENDDO;

  EXEC SQL
    CLOSE ifs_cursor;

end-proc;

//------------ Exit the program.
dcl-proc exit;
  dcl-pi *n ;
  end-pi;

  *inlr = *on ;
  return ;

end-proc;
