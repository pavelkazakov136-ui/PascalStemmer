PROGRAM GroupWords(INPUT, OUTPUT);
USES 
  StrUnit, PorterStemmer;
VAR
  InFile, OuFile: TEXT;
  CountSum, CurrCount: INTEGER;
  CurrentWord: Str;

PROCEDURE InitFiles(VAR InF, OuF: TEXT);
BEGIN
  ASSIGN(InF, 'OUTPUT.txt');
  RESET(InF);
  ASSIGN(OuF, 'RESULT.txt');
  REWRITE(OuF)
END;

PROCEDURE WriteGroupAndDispose(VAR OuF: TEXT; VAR Sum: INTEGER);
BEGIN{WriteGroupAndDispose}
  CallWriteGroup(OuF);
  WRITELN(OuFile, ' ', Sum);
  Sum := 0;
  CallDisposeGroup
END;{WriteGroupAndDispose}

BEGIN{GroupWords}
  InitFiles(InFile, OuFile);
  CallReadChars(InFile, CurrentWord); 
  READ(InFile, CountSum);
  CallAddGroup(CurrentWord);
  WHILE NOT EOF(InFile)
  DO
    BEGIN
      CurrentWord := NIL;
      CallReadChars(InFile, CurrentWord);
      IF CurrentWord <> NIL
      THEN
        BEGIN
          READ(InFile, CurrCount);
          IF CallRPSWordAndGroup(CurrentWord)
          THEN
            BEGIN
              CallAddGroup(CurrentWord);
              CountSum := CountSum + CurrCount
            END
          ELSE
            BEGIN
              WriteGroupAndDispose(OuFile, CountSum);
              CallAddGroup(CurrentWord);
              CountSum := CurrCount 
            END
        END
    END;
  WriteGroupAndDispose(OuFile, CountSum);
  WRITELN(OuFile)    
END.{GroupWords}
