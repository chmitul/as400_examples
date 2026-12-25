**FREE
Ctl-Opt Main(JSONEX05G) option(*nodebugio:*srcstmt) dftactgrp(*no);

dcl-s wjsonString varchar(2000);
dcl-s wid packed(3:0) ;
dcl-s wname varchar(25);
dcl-s wstreet varchar(50);
dcl-s wzip varchar(10);
dcl-s wcity varchar(30) ;
dcl-s wcourse varchar(25) ;
dcl-s wyear packed(4:0) ;
dcl-s wschoolName varchar(50) ;
dcl-s wmsg varchar(50);
dcl-s wlength packed(2:0) ;

Dcl-Proc JSONEX05G;
  Dcl-Pi *N;
  End-Pi;

  initialize() ;
  parseJson() ;
  //displayJson() ;
  exit() ;

End-Proc;

dcl-proc initialize;
  dcl-pi *n ;
  end-pi;

  wjsonString = '{"schoolName":"Lincoln High School",' +
                '"students":[' +
                '{"id":101,"sname":"John Smith",' +
                '"address":{"street":"123 Main St","city":"Springfield","zip":"62701"},' +
                '"enrollment":{"course":"Mathematics","year":2026}},' +
                '{"id":102,"sname":"Jane Doe",' +
                '"address":{"street":"456 Oak Ave","city":"Springfield","zip":"62701"},' +
                '"enrollment":{"course":"English","year":2026}},' +
                '{"id":103,"sname":"Bob Johnson",' +
                '"address":{"street":"789 Elm Rd","city":"Springfield","zip":"62702"},' +
                '"enrollment":{"course":"Science","year":2026}}' +
                ']}';
end-proc;

dcl-proc parseJson;
  dcl-pi *n ;
  end-pi;

// parse root level
  exec sql
    select schoolName
    into :wschoolname
    from json_table(:wjsonString,'$' columns(
    schoolName varchar(50) path '$.schoolName'))
    fetch first 1 row only;

  wmsg = 'school name is ' + wschoolName ;
  dsply wmsg ;

// parse array deep level.

  exec sql
    declare json_csr cursor for
    select id,sname,street, city, zip, course, year
    from json_table(:wjsonString,
    '$.students[*]' columns(
    id numeric(3,0) path '$.id',
    sname varchar(25) path '$.sname',
    street varchar(50) path '$.address.street',
    city varchar(30) path '$.address.city',
    zip varchar(10) path '$.address.zip',
    course varchar(30) path '$.enrollment.course',
    year numeric(4,0) path '$.enrollment.year'
    )) ;

  exec sql
    open json_csr ;

  if sqlcode = 0 ;
    exec sql
      fetch next from json_csr into :wid,:wname,:wstreet,:wcity,:wzip,:wcourse,:wyear ;

    dow sqlcode = 0 ;
      wlength = %len(%Trim(%char(wid))+%trim(wname) + %trim(wstreet) + %trim(wcity) + %trim(wzip)) ;

      if wlength <= 52 ;
        wmsg = %Trim(%char(wid))+%trim(wname) + %trim(wstreet) + %trim(wcity) + %trim(wzip) ;
        dsply wmsg ;
      else ;
        dsply 'length is greater than 52' ;
      endif ;

      exec sql
      fetch next from json_csr into :wid,:wname,:wstreet,:wcity,:wzip,:wcourse,:wyear ;

    enddo ;
  else ;
    // Problem in opening the cursor.
  endif ;

  exec sql
    close json_csr ;

end-proc;

dcl-proc exit;
  dcl-pi *n ;
  end-pi;

  *inlr = *on ;
  return ;

end-proc;

