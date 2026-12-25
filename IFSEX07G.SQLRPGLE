**FREE
Ctl-Opt Main(IFSEX07G) option(*nodebugio:*srcstmt) dftactgrp(*NO);

dcl-s wfilepath varchar(256);
dcl-s wsearch varchar(50);
dcl-s wpattern varchar(52) ;
dcl-s wobjtype varchar(10);
dcl-s wdisplay varchar(52) ;
dcl-s wlineno int(10) ;
dcl-s wline varchar(256);

dcl-c wfilename 'names.txt' ;
dcl-c wcommonpath '/home/MICHAWDA/' ;

Dcl-Proc IFSEX07G;
  Dcl-Pi *N;
  End-Pi;

  initialize();
  if filefound() ;
    search() ;
  endif ;
  exit() ;
End-Proc;

dcl-proc initialize;
  dcl-pi *n ;
  end-pi;

  wfilepath = wcommonpath + wfilename ;
  wsearch = 'da' ;

end-proc;

dcl-proc filefound;
  dcl-pi *n ind;
  end-pi;

  exec sql
    select object_type into :wobjtype
    from table(qsys2.ifs_object_statistics(:wfilepath))
    fetch first 1 row only ;

  if sqlcode = 0 ;
    // file found
    return '1' ;
  else ;
    // file not found
    return '0' ;
  endif ;

end-proc;

dcl-proc search;
  dcl-pi *n ;
  end-pi;

  wpattern = '%' + wsearch + '%' ;

  exec sql
    declare filter_csr cursor for
    select line_number, cast(line as varchar(256))
    from table(qsys2.ifs_read(:wfilepath))
    where upper(cast(line as varchar(256))) like upper(:wpattern)
    order by line_number ;

  exec sql
    open filter_csr ;

  if sqlcode <> 0 ;
    // Not able to open the cursor
    *inlr = *on ;
    return ;
  endif ;

  dow '1' ;

    exec sql
      Fetch from filter_csr
      into :wlineno,:wline ;

    if sqlcode <> 0 ;
      leave ;
    endif ;

    wdisplay = 'Line' + %char(wlineno) + ':' + wline ;
    dsply wdisplay ;

  enddo ;

  exec sql
    close filter_csr ;

end-proc;

dcl-proc exit;
  dcl-pi *n ;
  end-pi;

  *inlr = *on ;
  return ;

end-proc;



