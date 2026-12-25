**free
ctl-opt option(*Nodebugio : *srcstmt) debug(*yes) ;
ctl-opt dftactgrp(*no) main(main) ;

dcl-proc main ;

   dcl-pr QCMDEXC extpgm('QCMDEXC') ;
      *n char(100) const ;
      *n packed(15:5) const ;
   end-pr ;

   dcl-s pcmd char(100) ;
   dcl-s pCmdLen packed(15:5) ;

   pCmd = 'CHKOBJ OBJ(MISMLC/CHECK) OBJTYPE(*FILE)' ;

   monitor ;

      QCMDEXC(pcmd :%len(%Trim(pcmd))) ;
   on-excp 'CPF9801' ;
      snd-msg 'The object was not found' ;
   on-excp 'CPF9810' ;
      snd-msg 'Given library was not found' ;
   endmon ;


end-proc ;
