       dcl-pr QRCVDTAQ extpgm('QRCVDTAQ');
          DataQueue     char(10)    const;
          DataQueueLib  char(10)    const;
          DataLength    packed(5:0);
          Data          char(50);
          WaitTime      packed(5:0) const;
       end-pr;

       dcl-s Message       char(50);
       dcl-s MessageLength packed(5:0);

       QRCVDTAQ(
          'TESTDATAQ' :
          'MISMLC'    :
          MessageLength :
          Message :
          10
       );

       dsply %trim(Message);

       *inlr = *on;



