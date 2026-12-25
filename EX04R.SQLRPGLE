**FREE
Ctl-Opt Main(EX04R) option(*nodebugio:*srcstmt);

dcl-f EX04D workstn;

dcl-s wid packed(2:0) ;
dcl-s wname char(25) ;


Dcl-Proc EX04R;
  Dcl-Pi *N;
  End-Pi;

  *IN03 = '0' ;

  exec sql
    select * into :wid,:wname
    from mismlc/teacher
    where teachid = 5
    fetch first 1 row only ;

  if sqlcode = 0 ;
    did = wid ;
    dname = wname ;
  else ;
    dsply 'No record found to display' ;
  endif ;

  dou *in03 = '1' ;

    write headr ;
    write footr ;
    exfmt datar ;

  if dname = ' ';
    derror = 'Name cannot be left blank' ;
  elseif %len(dname) <= 3 ;
    derror = 'Name should contain atleast 3 characters' ;
  endif;

  if wname <> dname ;
    exec sql
      update mismlc/teacher set teachnam = :dname
      where teachid = :wid ;

    if sqlcode = 0 ;
      derror = 'Record updated successfully' ;
    else ;
      derror = 'Error while updating the record' ;
    endif ;
  endif ;

  exec sql
    select * into :wid,:wname
    from mismlc/teacher
    where teachid = 5
    fetch first 1 row only ;

  enddo ;

  if *In03 = '1' ;
    close EX04D ;
    return ;
  endif ;


End-Proc;
