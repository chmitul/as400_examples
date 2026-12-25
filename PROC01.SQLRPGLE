**free
ctl-opt option(*nodebugio : *srcstmt) main(main) ;
ctl-opt dftactgrp(*No) ;

dcl-proc main ;

    dcl-s gTotal packed(9:2) ;

    gtotal = calculatePrice(10:3:5) ;

    snd-msg 'The total amount is ' + %char(gTotal) ;

end-proc  ;

dcl-proc calculatePrice ;

   dcl-pi *n packed(9:2) ;
       pUnitPrice packed(9:2) const ;
       pQuantity  packed(5:0) const ;
       pDiscount  packed(5:2) const ;
   end-pi ;

   dcl-s subtotal packed(9:2) ;

   subtotal = (pUnitPrice * pQuantity)- pDiscount ;

   return subtotal ;

end-proc ;


