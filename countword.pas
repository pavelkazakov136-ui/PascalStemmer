PROGRAM CountWords(INPUT, OUTPUT);
USES 
  StrUnit, TreeUnit, MergeUnit;
CONST
  MaxTree = MAXINT;
VAR
  InFile, OuFile: TEXT;
  Word: Str;
  CountRoot: INTEGER;
BEGIN
  ASSIGN(InFile, 'INPUT.txt');
  RESET(InFile);
  ASSIGN(OuFile, 'OUTPUT.txt');
  REWRITE(OuFile);
  CountRoot := 0;
  WHILE NOT EOF(InFile)
  DO
    BEGIN
      IF CountRoot = MaxTree
      THEN
        BEGIN
          MergeChunk;
          CountRoot := 0
        END;
      Word := NIL;
      ReadChars(InFile, Word, TRUE);
      IF Word <> NIL
      THEN
        BEGIN
          CallInsert(Word);
          CountRoot := CountRoot + 1
        END
    END;
  IF CountRoot > 0
  THEN
    MergeChunk;
  FinalizeMerge(OuFile);
END.
