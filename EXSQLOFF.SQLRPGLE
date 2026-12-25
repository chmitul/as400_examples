**free
ctl-opt option(*nodebugio:*srcstmt) main(main) ;
ctl-opt dftactgrp(*NO) ;

dcl-s curoffset  packed(2:0) inz(0) ;
dcl-s newoffset  packed(2:0) inz(0) ;
dcl-s reqoffset  packed(2:0) inz(3) ;
dcl-c PAGE_SIZE 03;
dcl-s pageup ind inz(*Off) ;
dcl-s pagedown  ind inz(*Off) ;
dcl-s exit      ind inz(*off) ;

dcl-ds TeacherDS_T qualified template ;
   dsid packed(2:0) ;
   dsname varchar(25) ;
end-ds ;

dcl-pr getDetails packed(2:0);
   pOffset  packed(2:0) const;
   pDetails likeds(TeacherDS_T) dim(PAGE_SIZE);
end-pr;

dcl-ds teachds dim(page_size) likeds(TeacherDs_T) ;

dcl-proc main ;

dow exit = '0' ;

  if newoffset > 0 ;
    curoffset  = newoffset ;
  else ;
    curoffset = 0 ;
  endif ;

    select ;
    when pageDown = '0' and pageUp = '0' ;
       curoffset = 0 ;
       clear teachds ;
    newoffset =  getDetails(curoffset:teachds) ;
    when pageDown = '1' ;
       clear teachds ;
    newoffset =   getDetails(curoffset:teachds) ;
    when pageUP = '1' ;
       clear teachds ;
       curoffset -= reqoffset ;
    newoffset =   getdetails(curoffset:teachds) ;
    endsl ;
enddo ;

*inlr = '1' ;
return ;

end-proc ;
//***********************************************************
dcl-proc getDetails ;
   dcl-pi *n packed(2:0);
    pOffset  packed(2:0) const ;
    pDetails likeds(TeacherDS_T) dim(PAGE_SIZE);
   end-pi ;

dcl-s  i packed(2:0) inz(1) ;
dcl-s vTeachId  packed(2:0);
dcl-s vTeachNam varchar(25);
dcl-s PNEWOFFSET packed(2:0) ;

    pnewoffset =  pOffset ;
exec sql
  declare teachcsr cursor for
  select teachid,teachnam from teacher
      order by teachid offset :pOffset rows ;

exec sql
  open teachcsr ;

if sqlcode = 0 ;
   for i = 1 to PAGE_SIZE;

   exec sql
     fetch next from teachcsr into
       :vTeachId, :vTeachNam;

   if sqlcode = 100 ;
      leave ;
   endif ;

   pDetails(i).dsid   = vTeachId;
   pDetails(i).dsname = vTeachNam;


   If pageup <> '1' ;
      pnewoffset += 1 ;
   else ;
      pnewoffset -= 1 ;
   endif;

   endfor ;

   exec sql
      close teachcsr ;
endif ;
return pnewoffset ;
end-proc ;


