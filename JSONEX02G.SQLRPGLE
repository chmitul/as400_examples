**FREE
Ctl-Opt Main(JSONEX02G) option(*nodebugio:*srcstmt) dftactgrp(*NO);

dcl-s wjsonString varchar(1000) ;
dcl-s wid packed(3:0) ;
dcl-s wname varchar(25) ;
dcl-s wstreet varchar(100) ;
dcl-s wcity varchar(100) ;
dcl-s wmsg varchar(52) ;

Dcl-Proc JSONEX02G;
  Dcl-Pi *N;
  End-Pi;

  initialize() ;
  parseJson() ;
  displayJson() ;
  exit() ;

End-Proc;

dcl-proc initialize;
  dcl-pi *n ;
  end-pi;

  wjsonString = '{"pid":101,"pname":"John Smith",' +
                '"address":{"pstreet":"123 Main St","pcity":"Springfield"}}';

end-proc;

dcl-proc parseJson;
  dcl-pi *n ;
  end-pi;

  exec sql
    select wid,wname,wstreet,wcity
    into :wid,:wname,:wstreet,:wcity
    from json_table(:wjsonString,
    '$' columns (
    wid numeric(3,0) path '$.pid',
    wname varchar(25) path '$.pname',
    wstreet varchar(100) path '$.address.pstreet',
    wcity varchar(100) path '$.address.pcity'
    )) fetch first 1 row only ;

    if sqlcode <> 0 ;
      dsply 'error in parsing the json' ;
    endif ;

end-proc;

dcl-proc displayJson ;
  dcl-pi *n ;
  end-pi;

  wmsg = %trim(wname) ;
  dsply wmsg ;
  wmsg = %trim(wstreet) ;
  dsply wmsg ;

  wmsg = %trim(wcity) ;
  dsply wmsg ;

end-proc;

dcl-proc exit;
  dcl-pi *n ;
  end-pi;

  *inlr = *on ;
  return ;

end-proc;

