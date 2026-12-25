**Free

ctl-opt dftactgrp(*no) actgrp('MYACTGRP');

dcl-s apiEndpoint char(100) inz('https://api.example.com/data');
dcl-s responseData char(2000);

dcl-ds ResponseDataDs qualified;
  status char(3);
  message char(2000);
end-ds;

// Prototype for HTTPGETC
dcl-pr HTTPGETC extpgm('HTTPGETC');
  url char(100) const;
  data char(2000) options(*varsize);
  datalen int(10) const;
  response char(2000) options(*varsize);
  resplen int(10) const;
  headers char(2000) options(*varsize);
  hdrlen int(10) const;
  status char(3);
end-pr;

// Main program logic
HTTPGETC(apiEndpoint : '' : 0 : responseData : %len(responseData) : '' : 0 : ResponseDataDs.status);

// Check the status and process the response
if (ResponseDataDs.status = '200');
  // Successful response, process responseData as needed
  dsply ('Data received: ') ;
else;
  // Handle error, check ResponseData.message for details
  dsply ('Error: ' + ResponseDataDs.message);
endif;

*inlr = *on;
