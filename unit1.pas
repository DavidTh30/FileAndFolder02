unit Unit1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Menus, LazUTF8,
  process, LCLProc;

type

  { TForm1 }

  TForm1 = class(TForm)
    Button1: TButton;
    Button10: TButton;
    Button11: TButton;
    Button12: TButton;
    Button13: TButton;
    Button14: TButton;
    Button15: TButton;
    Button16: TButton;
    Button2: TButton;
    Button3: TButton;
    Button4: TButton;
    Button5: TButton;
    Button6: TButton;
    Button7: TButton;
    Button8: TButton;
    Button9: TButton;
    MainMenu1: TMainMenu;
    Memo1: TMemo;
    MenuFolder: TMenuItem;
    MenuOpenFolder: TMenuItem;
    procedure Button10Click(Sender: TObject);
    procedure Button11Click(Sender: TObject);
    procedure Button12Click(Sender: TObject);
    procedure Button13Click(Sender: TObject);
    procedure Button14Click(Sender: TObject);
    procedure Button15Click(Sender: TObject);
    procedure Button16Click(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure Button3Click(Sender: TObject);
    procedure Button4Click(Sender: TObject);
    procedure Button5Click(Sender: TObject);
    procedure Button6Click(Sender: TObject);
    procedure Button7Click(Sender: TObject);
    procedure Button8Click(Sender: TObject);
    procedure Button9Click(Sender: TObject);
    procedure MenuOpenFolderClick(Sender: TObject);
  private

  public
    function GetCommandOutput(const ACommand: string): string;
    procedure RunExternalAppInMemo(DosApp:String;AMemo:TMemo);
    procedure Log(const s : string);
    procedure Log(Const Fmt : String; const Args : Array of const);
  end;

  type
    TByte8Array = array [0..7] of byte;

  type
   TMemployee = Record
   strName : String[20];
   sinContent : Single;
 end;

var
  Form1: TForm1;

implementation

{$R *.lfm}

{ TForm1 }

//https://wiki.freepascal.org/File_types

function TForm1.GetCommandOutput(const ACommand: string): string;
var
  AProcess: TProcess;
  AStringList: TStringList;
begin
  AProcess := TProcess.Create(nil);
  AStringList := TStringList.Create;
  try
    AProcess.Executable := 'cmd.exe'; // Use '/bin/sh' on Linux
    AProcess.Parameters.Add('/c');    // Use '-c' on Linux
    AProcess.Parameters.Add(ACommand);

    // poUsePipes is essential to capture output
    AProcess.Options := [poUsePipes, poWaitOnExit, poNoConsole];

    AProcess.Execute;

    AStringList.LoadFromStream(AProcess.Output);
    Result := AStringList.Text;
  finally
    AStringList.Free;
    AProcess.Free;
  end;
end;

procedure TForm1.RunExternalAppInMemo(DosApp:String;AMemo:TMemo);

    const READ_BYTES = 2048;
    var
    aProcess: TProcess; //TProcess is crossplatform is best way
    MemStream: TMemoryStream;
    NumBytes: LongInt;
    BytesRead: LongInt;
    Lines: TStringList;
  begin
   // A temp Memorystream is used to buffer the output
   MemStream := TMemoryStream.Create;
   Lines :=TStringList.Create;
   BytesRead := 0;

     aProcess := TProcess.Create(nil);
     aProcess.CommandLine := DosApp;
     aprocess.ShowWindow := swoHIDE;
     AProcess.Options := AProcess.Options + [poUsePipes];

     aProcess.Execute;
     while aProcess.Running do
     begin
       // make sure we have room
       MemStream.SetSize(BytesRead + READ_BYTES);

       // try reading it
       NumBytes := aProcess.Output.Read((MemStream.Memory + BytesRead)^, READ_BYTES);
       if NumBytes > 0 // All read() calls will block, except the final one.
          then Inc(BytesRead, NumBytes)
       else
          BREAK // Program has finished execution.
     end;
     MemStream.SetSize(BytesRead);
     Lines.LoadFromStream(MemStream);
     AMemo.lines.AddStrings(Lines);
     aProcess.Free;
     Lines.Free;
     MemStream.Free;
  end;

procedure TForm1.Log(const s : string);
begin
  Memo1.Lines.Add(s);
end;

procedure TForm1.Log(const Fmt : String; const Args : array of const);
begin
  Log(Format(Fmt,Args));
end;

function IsFileInUse02(FileName: string): Boolean;
var
  FS: TFileStream;
begin
  Result := False;
  try
    // Try to open for exclusive read/write
    FS := TFileStream.Create(FileName, fmOpenReadWrite or fmShareExclusive);
    FS.Free;
  except
    on E: EFOpenError do
      Result := True; // File is locked or in use
  end;
end;

//Read entire file fnam into a string
function readstream(fnam: string): string;
var
  strm: TFileStream;
  n: longint;
  txt: string;
begin
  txt := '';
  strm := TFileStream.Create(fnam, fmOpenRead or fmShareDenyWrite);
  try
    n := strm.Size;
    SetLength(txt, n);
    strm.Read(txt[1], n);
  finally
    strm.Free;
  end;
  result := txt;
end;

//Read 8 bytes of fnam into a byte array
function readstream(fnam: string; position: integer): TByte8Array;
var
  strm : TFileStream;
begin
  strm := TFileStream.Create(fnam, fmOpenRead or fmShareDenyWrite);
  try
    strm.Position:=position;
    strm.Read (Result[0],8);
  finally
    strm.Free;
  end;
end;

//Write a string txt to the file fnam
procedure writestream(fnam: string; txt: string);
var
  strm: TFileStream;
  n: longint;
begin
  if FileExists(fnam) then
    strm := TFileStream.Create(fnam, fmOpenReadWrite)
  else
    strm := TFileStream.Create(fnam, fmCreate);   //fmOpenReadWrite fmShareDenyWrite fmCreate fmOpenRead or fmShareDenyNone
  n := Length(txt);
  try
    //showmessage(strm.Size.ToString);
    strm.Position := strm.Size;

    strm.Write(txt[1], n);

  finally
    strm.Free;
  end;
end;

procedure TForm1.Button1Click(Sender: TObject);
var
  txt: string;
begin
  txt:=readstream('example.txt')
end;

procedure TForm1.Button10Click(Sender: TObject);
var
  datFile : File of TMemployee;
  recData : TMemployee;
begin
  //Assign(datFile, 'example.txt');
  //{$mode objfpc}
  AssignFile(datFile, 'example.txt'); // calls the above, only mode ObjFpc and mode Delphi

  Reset(datFile);

  Seek(datFile, 0);        // position file pointer at start of first record
  Read(datFile, recData);  // read first record into recData variable

  recData.sinContent := 1602.22; // update record

  Seek(datFile, 0);              // position file pointer at start of first record
  Write(datFile, recData);       // write first record back

  //Close(datFile);  // closes the file
  //{$mode objfpc}
  CloseFile(datFile);  // calls the above, only modes that use objpas.
end;

procedure TForm1.Button11Click(Sender: TObject);
var
  strm : TByte8Array;
begin
  strm:=readstream('example.txt',0)
end;

procedure TForm1.Button12Click(Sender: TObject);
begin
  writestream('example.txt','Hello');
end;

procedure TForm1.Button13Click(Sender: TObject);
var
  Size: Int64;
  H:THandle;
begin
  H := FileOpen('example.txt', fmOpenRead or fmShareDenyNone);
  //H:=GetFileHandle(fileout);
  Size := FileSeek(H, 0, fsFromEnd); //  FileSize(fileout);
  showmessage('Size='+Size.ToString);
  FileClose(H);
end;

procedure TForm1.Button14Click(Sender: TObject);
const
  BUF_SIZE = 2048; // Buffer size for reading the output in chunks

var
  AProcess     : TProcess;
  OutputStream : TStream;
  BytesRead    : longint;
  Buffer       : array[1..BUF_SIZE] of byte;
  TTT:TStringList;
begin
  // Set up the process; as an example a recursive directory search is used
  // because that will usually result in a lot of data.
  AProcess := TProcess.Create(nil);

  // The commands for Windows and *nix are different hence the $IFDEFs
  {$IFDEF Windows}
    // In Windows the dir command cannot be used directly because it's a build-in
    // shell command. Therefore cmd.exe and the extra parameters are needed.
    //AProcess.CommandLine:='c:\windows\system32\cmd.exe';
    AProcess.Executable := 'c:\windows\system32\cmd.exe';
    AProcess.Parameters.Add('/c');
    AProcess.Parameters.Add('dir/w');
    //AProcess.Parameters.Add('ping '+'127.0.0.1');     //'dir /s c:\windows' //'dir /w'
  {$ENDIF Windows}

  // Process option poUsePipes has to be used so the output can be captured.
  // Process option poWaitOnExit can not be used because that would block
  // this program, preventing it from reading the output data of the process.
  AProcess.Options := [poUsePipes];
  //AProcess.Options := AProcess.Options + [poUsePipes];

  AProcess.ShowWindow:=swoHide;   //swoShow   //swoHide
  Log('>> %s',['Please wait']);

  // Start the process (run the dir/ls command)
  AProcess.Execute;

  TTT:=TStringList.Create;

  // Create a stream object to store the generated output in. This could
  // also be a file stream to directly save the output to disk.
  OutputStream := TMemoryStream.Create;

  // All generated output from AProcess is read in a loop until no more data is available
  repeat
    // Get the new data from the process to a maximum of the buffer size that was allocated.
    // Note that all read(...) calls will block except for the last one, which returns 0 (zero).
    BytesRead := AProcess.Output.Read(Buffer, BUF_SIZE);

    // Add the bytes that were read to the stream for later usage
    OutputStream.Write(Buffer, BytesRead);

    OutputStream.Position := OutputStream.Position-BytesRead;
    TTT.LoadFromStream(OutputStream);
    //Memo1.Text:= Memo1.Text+TTT.Text;
    Memo1.Text:= Memo1.Lines.Text+TTT.Text;
    //Memo1.Text:= Copy(Memo1.Text, 1, Length(Memo1.Text) - Length(LineEnding)) +TTT.Text;
    //Memo1.Append(TTT.Text);
    //Memo1.Lines.Add(TTT.Text);
    Memo1.Update;

  until BytesRead = 0;  // Stop if no more data is available

  // The process has finished so it can be cleaned up
  AProcess.Free;



  //OutputStream.Position := 0;
  //TTT.LoadFromStream(OutputStream);
  //Log('>> %s',[TTT.Text]);
  TTT.Free;

  ////data can be shown on screen
  //with TStringList.Create do
  //begin
  //  OutputStream.Position := 0; // Required to make sure all data is copied from the start
  //  LoadFromStream(OutputStream);
  //  Log('>> %s',[Text]);
  //  Free
  //end;

  // Clean up
  OutputStream.Free;
end;

procedure TForm1.Button15Click(Sender: TObject);
begin
  RunExternalAppInMemo('cmd /c ping 127.0.0.1',Memo1);
end;

procedure TForm1.Button16Click(Sender: TObject);
begin
  Memo1.Text:= GetCommandOutput('ping 127.0.0.1');
end;

procedure TForm1.Button2Click(Sender: TObject);
var
   datFile    : File of Char;
   chrContent : Char;
   //datFile : File of Byte;    // always reads and writes a character
   //datFile : File of Char;    // always reads and writes a character
   //datFile : File of Integer; // always reads and writes two characters
   Size: Int64;
begin
   Assignfile(datFile, 'example.txt');  // Assigns the name of the file to the variable txtFile and opens the file
   ReWrite(datFile);                    // File will be overwritten if it exists
   chrContent := 'A';
   Write(datFile, chrContent);          // Write the first character to the new file

   Size := FileSize(datFile);
   //showmessage('Size='+Size.ToString);

   CloseFile(datFile);  // closes the file
end;

procedure TForm1.Button3Click(Sender: TObject);
var
   datFile    : File of char;
   chrContent : Char;
   Size: Int64;
begin
   AssignFile(datFile, 'example.txt');
   Reset(datFile);                    // Sets the file pointer to the beginning of the file
   Seek(datFile, FileSize(datFile));  // Determines the end of the file and sets the file pointer to the end
   chrContent := 'b';
   Write(datFile, chrContent);        // Write another character at the end of the file

   Size := FileSize(datFile);
   //showmessage('Size='+Size.ToString);

   CloseFile(datFile);  // closes the file
end;

procedure TForm1.Button4Click(Sender: TObject);
var
   datFile    : File of Char;
   chrContent : Char;
begin
   AssignFile(datFile, 'example.txt');
   Reset(datFile);                     // Sets the file pointer to the beginning of the file
   Seek (datFile, 1);                  // Set the file pointer to the _second_ character in the file
   chrContent := 'f';
   Write(datFile, chrContent);         // Overwrite the second character in the file
   CloseFile(datFile);  // closes the file
end;

procedure TForm1.Button5Click(Sender: TObject);
var
   datFile    : File of Char;
   chrContent : Char;
begin
   AssignFile(datFile, 'example.txt');
   Reset(datFile);

   while not eof(datFile)           // keep reading as long as there is data to read
     do begin
       read(datFile, chrContent);   // reads a single character into chrContent variable
     end;

   CloseFile(datFile);
end;

procedure TForm1.Button6Click(Sender: TObject);
var
  datFile : File of TMemployee;
  recData : TMemployee;
  Size: Int64;
begin
  //Assign(datFile, 'example.txt');
  //{$mode objfpc}
  AssignFile(datFile, 'example.txt'); // calls the above, only mode ObjFpc and mode Delphi

  // An existing file is deleted and re-created
  ReWrite(datFile);

  Size := FileSize(datFile);

  //Close(datFile);  // closes the file
  //{$mode objfpc}
  CloseFile(datFile);  // calls the above, only modes that use objpas.
end;

procedure TForm1.Button7Click(Sender: TObject);
var
  datFile : File of TMemployee;
  recData : TMemployee;
  Size: Int64;
begin
  //Assign(datFile, 'example.txt');
  //{$mode objfpc}
  AssignFile(datFile, 'example.txt'); // calls the above, only mode ObjFpc and mode Delphi

  // fill the record
  recData.strName := 'abcdefghij';
  recData.sinContent := 1700.21;

  Reset(datFile);          // Set the file pointer to the beginning of the file
  Seek(datFile, 0);        // position file pointer at start of first record

  // write the record to the file
  Write(datFile, recData);

  Size := FileSize(datFile);

  //Close(datFile);  // closes the file
  //{$mode objfpc}
  CloseFile(datFile);  // calls the above, only modes that use objpas.
end;

procedure TForm1.Button8Click(Sender: TObject);
var
  datFile : File of TMemployee;
  recData : TMemployee;
begin
  //Assign(datFile, 'example.txt');
  //{$mode objfpc}
  AssignFile(datFile, 'example.txt'); // calls the above, only mode ObjFpc and mode Delphi

  Reset(datFile);          // Set the file pointer to the beginning of the file

  Read(datFile, recData);  // Reads a record from the file
  //Close(datFile);  // closes the file
  //{$mode objfpc}
  CloseFile(datFile);  // calls the above, only modes that use objpas.
end;

procedure TForm1.Button9Click(Sender: TObject);
var
  datFile : File of TMemployee;
  recData : TMemployee;
begin
  //Assign(datFile, 'example.txt');
  //{$mode objfpc}
  AssignFile(datFile, 'example.txt'); // calls the above, only mode ObjFpc and mode Delphi

  Reset (datFile);

  while not eof(datFile)      // as long as data can still be read
    do begin
      read(datFile, recData); // read record from file
    end;

  //Close(datFile);  // closes the file
  //{$mode objfpc}
  CloseFile(datFile);  // calls the above, only modes that use objpas.
end;

procedure TForm1.MenuOpenFolderClick(Sender: TObject);
var
  FileName_: string;
begin
  FileName_:=paramstr(0);
  SysUtils.ExecuteProcess(UTF8ToSys('explorer.exe'), '/select,'+FileName_, []);
  //SysUtils.ExecuteProcess(UTF8ToSys('explorer.exe'), '/select,', []);
end;

end.

