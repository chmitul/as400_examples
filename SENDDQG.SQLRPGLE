       dcl-pr QSNDDTAQ extpgm('QSNDDTAQ');
          DataQueue    char(10)    const;
          DataQueueLib char(10)    const;
          DataLength   packed(5:0) const;
          Data         char(300)   const;
       end-pr;

       dcl-s Message    varchar(300);
       dcl-s DataLength packed(5:0);

       Message = 'Data Queue Testing';


       DataLength = %len(Message);


       QSNDDTAQ(
          'TESTDATAQ' :
          'MISMLC'    :
          DataLength  :
          Message
       );

       *inlr = *on;







