//------------------------------------------------------------------------------
//
//  DD_VOXEL: DelphiDoom Voxel Editor
//  Copyright (C) 2013-2026 by Jim Valavanis
//
//  This program is free software; you can redistribute it and/or
//  modify it under the terms of the GNU General Public License
//  as published by the Free Software Foundation; either version 2
//  of the License, or (at your option) any later version.
//
//  This program is distributed in the hope that it will be useful,
//  but WITHOUT ANY WARRANTY; without even the implied warranty of
//  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
//  GNU General Public License for more details.
//
//  You should have received a copy of the GNU General Public License
//  along with this program; if not, write to the Free Software
//  Foundation, Inc., 59 Temple Place - Suite 330, Boston, MA
//  02111-1307, USA.
//
// DESCRIPTION:
//  Export to LDD form 
//
//------------------------------------------------------------------------------
//  E-Mail: jimmyvalavanis@yahoo.gr
//  Site  : https://sourceforge.net/projects/delphidoom-voxel-editor/
//          https://sourceforge.net/projects/delphidoom/files/DDVoxels/
//------------------------------------------------------------------------------

unit frm_exportldd;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, ComCtrls, ExtCtrls, Buttons, voxels;

type
  TExportLDDForm = class(TForm)
    BottomPanel: TPanel;
    ButtonPanel: TPanel;
    OKButton1: TButton;
    CancelButton1: TButton;
    MainPanel: TPanel;
    PreviewGroupBox: TGroupBox;
    Image1: TImage;
    frontSpeedButton: TSpeedButton;
    backSpeedButton: TSpeedButton;
    leftSpeedButton: TSpeedButton;
    rightSpeedButton: TSpeedButton;
    topSpeedButton: TSpeedButton;
    bottomSpeedButton: TSpeedButton;
    Bevel2: TBevel;
    Panel2: TPanel;
    Label1: TLabel;
    SelectZipFileButton: TSpeedButton;
    ZIPFileNameEdit: TEdit;
    SaveZIPDialog: TSaveDialog;
    FillModelCheckBox: TCheckBox;
    ThickenModelCheckBox: TCheckBox;
    GenerateSupportsCheckBox: TCheckBox;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure SpeedButtonClick(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure SelectZipFileButtonClick(Sender: TObject);
    procedure FillModelCheckBoxClick(Sender: TObject);
    procedure ThickenModelCheckBoxClick(Sender: TObject);
    procedure GenerateSupportsCheckBoxClick(Sender: TObject);
  private
    { Private declarations }
  protected
    vox: voxelbuffer_p;
    brickvoxsize: integer;
    procedure UpdateControls;
    procedure UpdateEnable;
  public
    { Public declarations }
    procedure SetModelVoxelParams(const avox: voxelbuffer_p; const avoxsize: integer);
  end;

implementation

{$R *.dfm}

uses
  vxe_defs,
  vxe_utils,
  main;

procedure TExportLDDForm.FormCreate(Sender: TObject);
var
  i: integer;
begin
  vox := nil;

  DoubleBuffered := True;
  for i := 0 to ComponentCount - 1 do
    if Components[i].InheritsFrom(TWinControl) then
      if not (Components[i] is TListBox) then
        (Components[i] as TWinControl).DoubleBuffered := True;

  Image1.Picture.Bitmap.PixelFormat := pf32bit;

  brickvoxsize := Form1.voxelsize;
  FillModelCheckBox.Checked := opt_lddfillmodel;
  ThickenModelCheckBox.Checked := opt_lddthickenmodel;
  GenerateSupportsCheckBox.Checked := opt_lddgeneratesupports;
end;

procedure TExportLDDForm.SetModelVoxelParams(const avox: voxelbuffer_p; const avoxsize: integer);
begin
  vox := avox;
  brickvoxsize := avoxsize;
  UpdateControls;
end;

procedure TExportLDDForm.UpdateControls;
var
  b, b2: TBitmap;
  buf2d: voxelbuffer2d_t;
  v: voxelview_t;
  x, y: integer;
  ln: PLongWordArray;
begin
  b := TBitmap.Create;
  try
    b.Width := 256;
    b.Height := 256;
    b.PixelFormat := pf32bit;
    b.Canvas.Brush.Style := bsSolid;
    b.Canvas.Brush.Color := clBlack;
    b.Canvas.Pen.Style := psSolid;
    b.Canvas.Pen.Color := clBlack;
    b.Canvas.FillRect(Rect(0, 0, 256, 256));

    if frontSpeedButton.Down then
      v := vv_front
    else if backSpeedButton.Down then
      v := vv_back
    else if leftSpeedButton.Down then
      v := vv_left
    else if rightSpeedButton.Down then
      v := vv_right
    else if topSpeedButton.Down then
      v := vv_top
    else if bottomSpeedButton.Down then
      v := vv_down
    else
      v := vv_none;
    vox_getviewbuffer(vox, brickvoxsize, @buf2d, v);

    b2 := TBitmap.Create;
    try
      b2.Width := brickvoxsize;
      b2.Height := brickvoxsize;
      b2.PixelFormat := pf32bit;
      for y := 0 to b2.Height - 1 do
      begin
        ln := b2.ScanLine[y];
        for x := 0 to b2.Width - 1 do
          ln[x] := RGBSwap(buf2d[x, y]);
      end;

      b.Canvas.StretchDraw(Rect(0, 0, 256, 256), b2);
      Image1.Picture.Bitmap.Canvas.Draw(0, 0, b);
    finally
      b2.Free;
    end;

    Image1.Invalidate;
  finally
    b.Free;
  end;
end;

procedure TExportLDDForm.FormShow(Sender: TObject);
begin
  UpdateEnable;
  UpdateControls;
end;

procedure TExportLDDForm.UpdateEnable;
var
  uName: string;
  e: boolean;
begin
  uName := Trim(ZipFileNameEdit.Text);
  e := uName <> '';
  OKButton1.Enabled := e;
  ThickenModelCheckBox.Enabled := not opt_lddfillmodel;
  GenerateSupportsCheckBox.Enabled := not opt_lddfillmodel;
end;

procedure TExportLDDForm.SpeedButtonClick(Sender: TObject);
begin
  UpdateControls;
end;

procedure TExportLDDForm.FormDestroy(Sender: TObject);
begin
  opt_lddfillmodel := FillModelCheckBox.Checked;
  opt_lddthickenmodel := ThickenModelCheckBox.Checked;
  opt_lddgeneratesupports := GenerateSupportsCheckBox.Checked;
end;

procedure TExportLDDForm.SelectZipFileButtonClick(Sender: TObject);
begin
  if SaveZIPDialog.Execute then
  begin
    ZipFileNameEdit.Text := SaveZIPDialog.FileName;
    ZipFileNameEdit.Hint := SaveZIPDialog.FileName;
    OKButton1.Enabled := True;
  end;
end;

procedure TExportLDDForm.FillModelCheckBoxClick(Sender: TObject);
begin
  opt_lddfillmodel := FillModelCheckBox.Checked;
  UpdateEnable;
end;

procedure TExportLDDForm.ThickenModelCheckBoxClick(
  Sender: TObject);
begin
  opt_lddthickenmodel := ThickenModelCheckBox.Checked;
end;

procedure TExportLDDForm.GenerateSupportsCheckBoxClick(
  Sender: TObject);
begin
  opt_lddgeneratesupports := GenerateSupportsCheckBox.Checked;
end;

end.
