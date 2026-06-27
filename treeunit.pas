UNIT TreeUnit;
INTERFACE
USES  
  StrUnit;
TYPE
  Tree = ^NodeType;
  NodeType = RECORD {слово, колво таких слов, максимальная длина узлов под узлом, ссылка на левое и правое дерево}
               Wrd: Str;
               Count: INTEGER;
               Height: INTEGER;
               LLink, RLink: Tree
             END;
PROCEDURE Insert(VAR Ptr: Tree; Data: Str);{вставка слова в поддерево}
PROCEDURE PrintTree(VAR F: TEXT; Ptr: Tree);{вывод информации поддерева}
PROCEDURE CallInsert(Data: Str);{вставка слова в дерево}
PROCEDURE CallPrintTree(VAR F: TEXT);{вывод информации дерева}
PROCEDURE DisposeTree(VAR Ptr: Tree);{очистка поддерева}
PROCEDURE CallDisposeTree;{очистить дерево}

IMPLEMENTATION
VAR 
  Root: Tree;
    
FUNCTION Max(A, B: INTEGER): INTEGER;
BEGIN{Max}
  IF A > B
  THEN
    Max := A
  ELSE
    Max := B
END;{Max}

FUNCTION Height(Ptr: Tree): INTEGER;
BEGIN{Height}
  IF Ptr = NIL
  THEN
    Height := 0
  ELSE
    Height := Ptr^.Height
END;{Height}

PROCEDURE RotateLeft(VAR Ptr: Tree);
VAR
  NewTree: Tree;
BEGIN{RotateLeft}
  NewTree := Ptr^.RLink;
  Ptr^.RLink := NewTree^.LLink;
  NewTree^.LLink := Ptr;
  Ptr^.Height := 1 + Max(Height(Ptr^.LLink), Height(Ptr^.RLink));
  NewTree^.Height := 1 + Max(Height(NewTree^.LLink), Height(NewTree^.RLink));
  Ptr := NewTree
END;{RotateLeft}

PROCEDURE RotateRight(VAR Ptr: Tree);
VAR
  NewTree: Tree;
BEGIN{RotateRight}
  NewTree := Ptr^.LLink;
  Ptr^.LLink := NewTree^.RLink;
  NewTree^.RLink := Ptr;
  Ptr^.Height := 1 + Max(Height(Ptr^.LLink), Height(Ptr^.RLink));
  NewTree^.Height := 1 + Max(Height(NewTree^.LLink), Height(NewTree^.RLink));
  Ptr := NewTree
END;{RotateRight}

PROCEDURE Balance(VAR Ptr: Tree);
VAR
  BF: INTEGER;
BEGIN{Balance}
  Ptr^.Height := 1 + Max(Height(Ptr^.LLink), Height(Ptr^.RLink));
  BF := Height(Ptr^.LLink) - Height(Ptr^.RLink);
  IF BF = 2
  THEN
    IF Height(Ptr^.LLink^.LLink) - Height(Ptr^.LLink^.RLink) < 0
    THEN
      BEGIN
        RotateLeft(Ptr^.LLink);
        RotateRight(Ptr)
      END
    ELSE
      RotateRight(Ptr)
  ELSE
    IF BF = -2
    THEN
      IF Height(Ptr^.RLink^.LLink) - Height(Ptr^.RLink^.RLink) > 0
      THEN
        BEGIN
          RotateRight(Ptr^.RLink);
          RotateLeft(Ptr)
        END
      ELSE
        RotateLeft(Ptr)
END;{Balance} 

PROCEDURE Insert(VAR Ptr: Tree; Data: Str);
VAR
  Cmp: INTEGER;
BEGIN {Insert}
  IF Ptr = NIL
  THEN
    BEGIN
      NEW(Ptr);
      Ptr^.Height := 1;
      Ptr^.Wrd := Data;
      Ptr^.LLink := NIL;
      Ptr^.RLink := NIL;
      Ptr^.Count := 1
    END
  ELSE
    BEGIN
      Cmp := CompareStr(Ptr^.Wrd, Data);
      IF Cmp = 0
      THEN
        Ptr^.Count := Ptr^.Count + 1
      ELSE
        BEGIN
          IF Cmp = 1
          THEN
            Insert(Ptr^.LLink, Data)
          ELSE
            Insert(Ptr^.RLink, Data);          
          Balance(Ptr);
        END                                                       
    END
END; {Insert}

PROCEDURE PrintTree(VAR F: TEXT; Ptr: Tree);
BEGIN {PrintTree}
  IF Ptr <> NIL
  THEN
    BEGIN
      PrintTree(F, Ptr^.LLink);
      WriteStr(F, Ptr^.Wrd);
      WRITELN(F, ' ', Ptr^.Count);
      PrintTree(F, Ptr^.RLink)
    END
END; {PrintTree}

PROCEDURE DisposeTree(VAR Ptr: Tree);
BEGIN {DisposeTree}
  IF Ptr <> NIL
  THEN
    BEGIN
      DisposeTree(Ptr^.LLink);
      DisposeTree(Ptr^.RLink);
      DisposeStr(Ptr^.Wrd);
      DISPOSE(Ptr);
      Ptr := NIL
    END
END; {DisposeTree}

PROCEDURE Init(VAR Root: Tree);
BEGIN {Init}
  Root := NIL 
END; {Init}

PROCEDURE CallDisposeTree;
BEGIN{CallDisposeTree}
  DisposeTree(Root)
END;{CallDisposeTree}

PROCEDURE CallInsert(Data: Str);
BEGIN{CallInsert}
  Insert(Root, Data)
END;{CallInsert}

PROCEDURE CallPrintTree(VAR F: TEXT);
BEGIN{CallPrintTree}
  PrintTree(F, Root)
END;{CallPrintTree}

BEGIN
  Init(Root)
END.
