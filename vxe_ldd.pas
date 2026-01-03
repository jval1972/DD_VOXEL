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
//  LDD Stuff
//
//------------------------------------------------------------------------------
//  E-Mail: jimmyvalavanis@yahoo.gr
//  Site  : https://sourceforge.net/projects/delphidoom-voxel-editor/
//          https://sourceforge.net/projects/delphidoom/files/DDVoxels/
//------------------------------------------------------------------------------

unit vxe_ldd;

interface

uses
  Windows,
  SysUtils,
  Classes,
  Graphics,
  vxe_lddconsts,
  voxels;

function LDD_NearestMaterialIndex(const c: LongWord): integer;

function LDD_NearestMaterialNum(const c: LongWord): integer;

function LDD_NearestMaterialRGB(const c: LongWord): LongWord;

procedure LDD_SetFlag(var flags: LongWord; const flag: LongWord);

procedure LDD_UnSetFlag(var flags: LongWord; const flag: LongWord);

function LDD_CheckFlag(const flags: LongWord; const flag: LongWord): LongWord;

type
  lddvoxelitem_t = record
    placedpartid: integer;
    meterial: integer;
    flags: LongWord;
  end;
  lddvoxelitem_p = ^lddvoxelitem_t;

  lddvoxellayeritems_t = array[0..MAXVOXELSIZE - 1, 0..MAXVOXELSIZE - 1] of lddvoxelitem_t;
  lddvoxellayeritems_p = ^lddvoxellayeritems_t;

var
  layervalidcount: Int64 = 0;

type
  TLDDVoxelLayer = class(TObject)
  protected
    flayerno: integer;
    fvalidcount: Int64;
    finitvalidcount: Int64;
    fitems: lddvoxellayeritems_p;
    ffilename: string;
  public
    constructor Create(const alayerno: Integer); virtual;
    destructor Destroy; override;
    function SaveToTempFile: Boolean;
    function LoadFromTempFile: Boolean;
    procedure IncValidCount;
    property validcount: Int64 read fvalidcount write fvalidcount;
    property layerno: Integer read flayerno;
    property filename: string read ffilename;
    property items: lddvoxellayeritems_p read fitems write fitems;
  end;

const
  NUMCACHEDLAYERS = 5;

type
  cachedlayer_t = record
    items: lddvoxellayeritems_t;
    index: integer;
    available: Boolean;
  end;
  cachedlayer_p = ^cachedlayer_t;

type
  TLDDVoxelLayerManager = class(TObject)
  private
    CachedLayers: array[0..NUMCACHEDLAYERS - 1] of cachedlayer_t;
  protected
    flayers: array[0..MAXVOXELSIZE - 1] of TLDDVoxelLayer;
    fnumlayers: Integer;
    fvoxelsize: Integer;
    fvox: voxelbuffer_p;
    function CheckBlancLayer(const id: Integer): Boolean;
    procedure UpdateLayerMaterial(const id: Integer);
    procedure UpdateLayerVisibility(const id: Integer);
    function UpdateLayerVoids(const id: Integer): Integer;
    function GetLayer(Index: Integer): lddvoxellayeritems_p;
  public
    constructor Create(const avox: voxelbuffer_p; const avoxelsize: Integer); virtual;
    destructor Destroy; override;
    property Layers[Index: Integer]: lddvoxellayeritems_p read GetLayer;
    property numlayers: Integer read fnumlayers;
    property voxelsize: Integer read fvoxelsize;
    property vox: voxelbuffer_p read fvox;
  end;

type
  lddlookupitem_t = record
    material: lddmaterial_p;
    numparts: integer;
    parts: array[0..NUMLDDPARTS - 1] of lddpart_p;
    numplacedparts: integer;
    placedparts: array[0..NUMLDDPLACEDPARTS - 1] of lddplacedpart_p;
    flags: LongWord;
  end;
  lddlookupitem_p = ^lddlookupitem_t;

  lddlookupdata_t = array[0..NUMLDDMATERIALS - 1] of lddlookupitem_t;
  lddlookupdata_p = ^lddlookupdata_t;
  lddlookup_t = array[0..MAXLDDMATERIALNUM - 1] of lddlookupitem_p;
  lddlookup_p = ^lddlookup_t;

const
  MAXCANDIDATES = 50;
  MAXCONNECTIONS = 256;

type
  lddcandidatebrick_t = record
    material: lddmaterial_p;
    placedpart: lddplacedpart_p;
    x, y, z: Integer;
    area: Integer;
    numbottomconnections: Integer;
    numtopconnections: Integer;
//    bottomconnections: array[0..MAXCONNECTIONS - 1] of Integer; // array of placedpartid
    bottomconnectionsarea: Integer;
    Score: Double;
  end;
  lddcandidatebrick_p = ^lddcandidatebrick_t;
  lddcandidatebrick_a = array[0..$FFFF] of lddcandidatebrick_t;
  lddcandidatebrick_pa = ^lddcandidatebrick_a;

type
  TLDDBrick = class(TObject)
  protected
    fnumcandidates: integer;
    fcandidates: array[0..MAXCANDIDATES - 1] of lddcandidatebrick_t;
    fplacedpart: lddplacedpart_p;
    fmaterial: Integer;
    fxpos, fzpos: Integer;
    flayer: Integer;
    fid: Integer;
    fmode: LongWord;
    flddmgr: TLDDVoxelLayerManager;
    function TestMaterial(const mat: integer): Integer;
    function EvaluateCandidate(const c: lddcandidatebrick_p): Double;
    procedure RemoveACandidate;
  public
    constructor Create(const amode: LongWord);
    function Test(const lddmgr: TLDDVoxelLayerManager; const alayer: Integer; const x, z: Integer): Integer;
    function BestCandidate: lddcandidatebrick_p;
    function LDDMapX: double;
    function LDDMapY: double;
    function LDDMapZ: double;
    property placedpart: lddplacedpart_p read fplacedpart write fplacedpart;
    property material: Integer read fmaterial write fmaterial;
    property xpos: Integer read fxpos write fxpos;
    property zpos: Integer read fzpos write fzpos;
    property id: Integer read fid write fid;
  end;

type
  TLDDVoxelConverter = class(TObject)
  private
    lddmgr: TLDDVoxelLayerManager;
    fmode: LongWord;
    groups: TStringList;
    fbricks: lddcandidatebrick_pa;
    fnumbricks: integer;
    frealnumbricks: integer;
    procedure GrowBricks;
  protected
    procedure _debug_savelayer_placedpartid(const l: Integer);
    procedure _debug_savelayer_material(const l: Integer);
    procedure ConvertLayer(const id: Integer);
    procedure ClearGroups;
    procedure AddBrick(const b: lddcandidatebrick_p; const layer: lddvoxellayeritems_p);
    function CheckLayerHasGaps(const layer: lddvoxellayeritems_p): Boolean;
    procedure GenerateLXFML(const lst: TStringList);
  public
    constructor Create(const avox: voxelbuffer_p; const avoxelsize: Integer; const amode: LongWord); virtual;
    destructor Destroy; override;
    procedure Convert;
    procedure SaveToLXFML(const fname: string);
    procedure SaveToLXF(const fname: string);
  end;

implementation

uses
  vxe_defs, vxe_utils, vxe_zipfile, pngimage;

function LDD_ftoa(const x: double; const n, d: integer): string;
var
  fmt: string;
  i: integer;
begin
  fmt := '%' + IntToStr(n) + '.' + IntToStr(d) + 'n';
  Result := Format(fmt, [x]);
  for i := 1 to Length(Result) do
    if Result[i] in [',', DecimalSeparator] then
      Result[i] := '.';
end;

var
  XPIVOT_MAX: integer = 0;
  ZPIVOT_MAX: integer = 0;

var
  // Bricks lookup - LDDF_BRICK
  brickslookupdata: lddlookupdata_t;
  brickslookup: lddlookup_t;
  // Plates lookup - LDDF_PLATE
  plateslookupdata: lddlookupdata_t;
  plateslookup: lddlookup_t;
  // Bricks and plates - LDDF_PART
  partslookupdata: lddlookupdata_t;
  partslookup: lddlookup_t;

procedure LDD_InitData;
var
  i, j: integer;
  cnt: integer;

  procedure _find_pivot(const id: Integer);
  var
    x, z: integer;
  begin
    for z := 0 to 15 do
      for x := 0 to 15 do
        if LDDPLACEDPARTS[id].mask[z][x] = '1' then
        begin
          LDDPLACEDPARTS[id].xpivot := x;
          if x > XPIVOT_MAX then
            XPIVOT_MAX := x;
          LDDPLACEDPARTS[id].zpivot := z;
          if z > ZPIVOT_MAX then
            ZPIVOT_MAX := z;
          Exit;
        end;
  end;

  function _find_area(const id: Integer): integer;
  var
    x, z: integer;
    flg: LongWord;
  begin
    if LDDPLACEDPARTS[i].part = nil then
      flg := 0
    else
      flg := LDD_CheckFlag(LDDPLACEDPARTS[i].part.flags, LDDF_DONOTCHECKMASK);

    if flg <> 0 then
    begin
      Result := LDDPLACEDPARTS[i].maxx * LDDPLACEDPARTS[i].maxz;
      Exit;
    end;

    Result := 0;
    for z := 0 to 15 do
      for x := 0 to 15 do
        if LDDPLACEDPARTS[id].mask[z][x] = '1' then
          Inc(Result);
  end;

  procedure _link_lookup(const lookupdata: lddlookupdata_p; const lookup: lddlookup_p; const flags: LongWord);
  var
    mat, k, l: integer;
    ld: lddlookupitem_p;
  begin
    ZeroMemory(lookupdata, SizeOf(lddlookupdata_t));
    ZeroMemory(lookup, SizeOf(lddlookup_t));
    for mat := 0 to NUMLDDMATERIALS - 1 do
    begin
      ld := @lookupdata[mat];

      ld.material := @LDDMATERIALS[mat];

      ld.numparts := 0;
      ld.numplacedparts := 0;

      for k := 0 to NUMLDDUSEDPARTS - 1 do
        if LDDUSEDPARTS[k].lddmaterial = ld.material.lddmaterial then
          if LDD_CheckFlag(LDDUSEDPARTS[k].flags, flags) <> 0 then
          begin
            ld.parts[ld.numparts] := LDDUSEDPARTS[k].placedparts[0].part;
            Inc(ld.numparts);
            for l := 0 to LDDMAXORIENTATIONS - 1 do
              if LDDUSEDPARTS[k].placedparts[l] <> nil then
              begin
                ld.placedparts[ld.numplacedparts] := LDDUSEDPARTS[k].placedparts[l];
                Inc(ld.numplacedparts);
              end;
          end;

      ld.flags := flags;
      lookup[ld.material.lddmaterial] := ld;
    end;
  end;

begin
  for i := 0 to NUMLDDPLACEDPARTS - 1 do
  begin
    _find_pivot(i);
    for j := 0 to NUMLDDPARTS - 1 do
      if LDDPLACEDPARTS[i].partid = LDDPARTS[j].partid then
      begin
        LDDPLACEDPARTS[i].part := @LDDPARTS[j];
        LDDPARTS[j].area := _find_area(i);
        Break;
      end;
  end;

  // _link_lookup() must run after this
  for i := 0 to NUMLDDUSEDPARTS - 1 do
  begin
    for j := 0 to LDDMAXORIENTATIONS - 1 do
      LDDUSEDPARTS[i].placedparts[j] := nil;
    cnt := 0;
    for j := 0 to NUMLDDPLACEDPARTS - 1 do
    begin
      if LDDPLACEDPARTS[j].partid = LDDUSEDPARTS[i].partid then
      begin
        LDDUSEDPARTS[i].placedparts[cnt] := @LDDPLACEDPARTS[j];
        Inc(cnt);
        if cnt = LDDMAXORIENTATIONS then
          Break;
      end;
    end;
  end;

  _link_lookup(@brickslookupdata, @brickslookup, LDDF_BRICK);
  _link_lookup(@plateslookupdata, @plateslookup, LDDF_PLATE);
  _link_lookup(@partslookupdata, @partslookup, LDDF_PART);
end;

function LDD_LookUp(const mat: integer; const flags: LongWord): lddlookupitem_p;
begin
  if LDD_CheckFlag(flags, LDDF_PART) = LDDF_BRICK then
    Result := brickslookup[mat]
  else if LDD_CheckFlag(flags, LDDF_PART) = LDDF_PLATE then
    Result := plateslookup[mat]
  else
    Result := partslookup[mat];
end;

function LDD_NearestMaterialIndex(const c: LongWord): integer;
var
  i: integer;
  mx: Double;
  dist: Double;
  r, g, b: integer;
begin
  Result := 0;
  r := GetRValue(c);
  g := GetGValue(c);
  b := GetBValue(c);
  mx := Sqr(r - LDDMATERIALS[0].red) + Sqr(g - LDDMATERIALS[0].green) + Sqr(b - LDDMATERIALS[0].blue);

  for i := 1 to NUMLDDMATERIALS - 1 do
  begin
    dist := Sqr(r - LDDMATERIALS[i].red) + Sqr(g - LDDMATERIALS[i].green) + Sqr(b - LDDMATERIALS[i].blue);
    if dist < mx then
    begin
      mx := dist;
      Result := i;
      if mx = 0 then
        Exit;
    end;
  end;
end;

function LDD_NearestMaterialNum(const c: LongWord): integer;
var
  idx: integer;
begin
  idx := LDD_NearestMaterialIndex(c);
  Result := LDDMATERIALS[idx].lddmaterial;
end;

function LDD_NearestMaterialRGB(const c: LongWord): LongWord;
var
  idx: integer;
begin
  idx := LDD_NearestMaterialIndex(c);
  Result := RGB(LDDMATERIALS[idx].red, LDDMATERIALS[idx].green, LDDMATERIALS[idx].blue);
end;

procedure LDD_SetFlag(var flags: LongWord; const flag: LongWord);
begin
  flags := flags or flag;
end;

procedure LDD_UnSetFlag(var flags: LongWord; const flag: LongWord);
begin
  flags := flags and not flag;
end;

function LDD_CheckFlag(const flags: LongWord; const flag: LongWord): LongWord;
begin
  Result := flags and flag;
end;

// *****************************************************************************
// TLDDVoxelLayer()
// *****************************************************************************

constructor TLDDVoxelLayer.Create(const alayerno: Integer);
var
  buf: array[0..4095] of char;
begin
  inherited Create;
  flayerno := alayerno;
  finitvalidcount := layervalidcount;
  IncValidCount;
  fitems := nil;
  ZeroMemory(@buf, SizeOf(buf));
  GetTempPath(SizeOf(buf), buf);
  ffilename := StrPas(buf) + '\layer_' + IntToStr(flayerno) + '_' + IntToStr(finitvalidcount);
end;

procedure TLDDVoxelLayer.IncValidCount;
begin
  inc(layervalidcount);
  fvalidcount := layervalidcount;
end;

function TLDDVoxelLayer.SaveToTempFile: Boolean;
var
  fs: TFileStream;
begin
  if fitems = nil then
  begin
    raise Exception.Create('TLDDVoxelLayer.SaveToTempFile(): Called with null items');
    Result := False;
    Exit;
  end;

  fs := TFileStream.Create(ffilename, fmCreate);
  try
    fs.Write(fitems^, SizeOf(lddvoxellayeritems_t));
  finally
    fs.Free;
  end;

  Result := True;
end;

function TLDDVoxelLayer.LoadFromTempFile: Boolean;
var
  fs: TFileStream;
begin
  Result := False;
  if fitems = nil then
  begin
    raise Exception.Create('TLDDVoxelLayer.LoadFromTempFile(): Called with null items');
    Exit;
  end;

  if not FileExists(ffilename) then
    Exit;

  fs := TFileStream.Create(ffilename, fmOpenRead);
  try
    Result := fs.Read(fitems^, SizeOf(lddvoxellayeritems_t)) = SizeOf(lddvoxellayeritems_t);
  finally
    fs.Free;
  end;
end;

destructor TLDDVoxelLayer.Destroy;
begin
  if FileExists(ffilename) then
    DeleteFile(ffilename);
  inherited Destroy;
end;

// *****************************************************************************
// TLDDVoxelLayerManager()
// *****************************************************************************

constructor TLDDVoxelLayerManager.Create(const avox: voxelbuffer_p; const avoxelsize: Integer);
var
  i: integer;
begin
  inherited Create;
  fvox := avox;
  fvoxelsize := avoxelsize;
  fnumlayers := avoxelsize;
  for i := 0 to fvoxelsize - 1 do
    if CheckBlancLayer(i) then
      Dec(fnumlayers)
    else
      Break;

  ZeroMemory(@CachedLayers, SizeOf(CachedLayers));

  for i := 0 to NUMCACHEDLAYERS - 1 do
  begin
    CachedLayers[i].index := -1;
    CachedLayers[i].available := True;
  end;

  for i := 0 to fnumlayers - 1 do
  begin
    flayers[i] := TLDDVoxelLayer.Create(i);
    flayers[i].items := @CachedLayers[0].items;
    flayers[i].SaveToTempFile;
    flayers[i].items := nil;
  end;

  // Update material
  for i := 0 to fnumlayers - 1 do
    UpdateLayerMaterial(i);

  // Update visibility - In Layers (0) & (fnumlayers -1) all points are visible
  for i := 1 to fnumlayers - 2 do
    UpdateLayerVisibility(i);

  // Detect outside areas - 2 passes
  for i := 1 to fnumlayers - 2 do
    UpdateLayerVoids(i);
  for i := fnumlayers - 2 downto 1 do
    UpdateLayerVoids(i);
end;

destructor TLDDVoxelLayerManager.Destroy;
var
  i: integer;
begin
  for i := 0 to fnumlayers - 1 do
    flayers[i].Free;

  inherited Destroy;
end;

function TLDDVoxelLayerManager.CheckBlancLayer(const id: Integer): Boolean;
var
  x, z: integer;
begin
  for x := 0 to fvoxelsize - 1 do
    for z := 0 to fvoxelsize - 1 do
      if fvox[x, id, z] <> 0 then
      begin
        Result := False;
        Exit;
      end;
  Result := True;
end;

procedure TLDDVoxelLayerManager.UpdateLayerMaterial(const id: Integer);
var
  pl: lddvoxellayeritems_p;
  x, y, z: Integer;
  c: LongWord;
  flag: LongWord;
begin
  y := fvoxelsize - id - 1;
  pl := Layers[id];

  if (id = 0) or (id = fnumlayers - 1) then
    flag := LDDF_BLANCOUTSIDE
  else
    flag := LDDF_BLANC;

  for x := 0 to fvoxelsize - 1 do
    for z := 0 to fvoxelsize - 1 do
    begin
      // Transform x axis to fit LDD
      c := fvox[fvoxelsize - 1 - x, y, z];
      if c <> 0 then
        pl[x, z].meterial := LDD_NearestMaterialNum(c)
      else
      begin
        if (x = 0) or (x = fvoxelsize - 1) or (z = 0) or (z = fvoxelsize - 1) then
          LDD_SetFlag(pl[x, z].flags, LDDF_BLANCOUTSIDE)
        else
          LDD_SetFlag(pl[x, z].flags, flag);
      end;
    end;
end;

procedure TLDDVoxelLayerManager.UpdateLayerVisibility(const id: Integer);
var
  pl1, pl2, pl3: lddvoxellayeritems_p;
  x, z: Integer;
begin
  if (id < 1) or (id >= fnumlayers - 1) then
  begin
    raise Exception.CreateFmt('TLDDVoxelLayerManager.UpdateLayerVisibility(): Invalid layer %d', [id]);
    Exit;
  end;

  pl1 := Layers[id - 1];
  pl2 := Layers[id];
  pl3 := Layers[id + 1];
  for x := 1 to fvoxelsize - 2 do
    for z := 1 to fvoxelsize - 2 do
    begin
      if (LDD_CheckFlag(pl2[x - 1, z].flags, LDDF_BLANC) = 0) and
         (LDD_CheckFlag(pl2[x + 1, z].flags, LDDF_BLANC) = 0) and
         (LDD_CheckFlag(pl2[x, z - 1].flags, LDDF_BLANC) = 0) and
         (LDD_CheckFlag(pl2[x, z + 1].flags, LDDF_BLANC) = 0) and
         (LDD_CheckFlag(pl1[x, z].flags, LDDF_BLANC) = 0) and
         (LDD_CheckFlag(pl3[x, z].flags, LDDF_BLANC) = 0) then
        LDD_SetFlag(pl2[x, z].flags, LDDF_INVISIBLE);
    end;
end;

function TLDDVoxelLayerManager.UpdateLayerVoids(const id: Integer): Integer;
const
  SUPPORTWIDTH = 2;
  SUPPORTDISTANCE = 8;
var
  pl1, pl2, pl3: lddvoxellayeritems_p;
  x, z: Integer;
  thickxz: packed array[0..MAXVOXELSIZE - 1, 0..MAXVOXELSIZE - 1] of 0..1;

  function floodfillstep: integer;
  begin
    Result := 0;
    if LDD_CheckFlag(pl2[x, z].flags, LDDF_BLANC) = LDDF_BLANC then
      if (LDD_CheckFlag(pl2[x + 1, z].flags, LDDF_BLANC) = LDDF_BLANCOUTSIDE) or
         (LDD_CheckFlag(pl2[x, z - 1].flags, LDDF_BLANC) = LDDF_BLANCOUTSIDE) or
         (LDD_CheckFlag(pl2[x, z + 1].flags, LDDF_BLANC) = LDDF_BLANCOUTSIDE) or
         (LDD_CheckFlag(pl1[x, z].flags, LDDF_BLANC) = LDDF_BLANCOUTSIDE) or
         (LDD_CheckFlag(pl3[x, z].flags, LDDF_BLANC) = LDDF_BLANCOUTSIDE) then
      begin
        LDD_UnSetFlag(pl2[x, z].flags, LDDF_BLANC);
        LDD_SetFlag(pl2[x, z].flags, LDDF_BLANCOUTSIDE);
        Result := 1;
      end;
  end;

begin
  Result := 0;

  if (id < 1) or (id >= fnumlayers - 1) then
  begin
    raise Exception.CreateFmt('TLDDVoxelLayerManager.UpdateLayerVoids(): Invalid layer %d', [id]);
    Exit;
  end;

  pl1 := Layers[id - 1];
  pl2 := Layers[id];
  pl3 := Layers[id + 1];

  for x := 1 to fvoxelsize - 2 do
    for z := 1 to fvoxelsize - 2 do
      Result := Result + floodfillstep;
  for x := fvoxelsize - 2 downto 1 do
    for z := 1 to fvoxelsize - 2 do
      Result := Result + floodfillstep;
  for x := 1 to fvoxelsize - 2 do
    for z := fvoxelsize - 2 downto 1 do
      Result := Result + floodfillstep;
  for x := fvoxelsize - 2 downto 1 do
    for z := fvoxelsize - 2 downto 1 do
      Result := Result + floodfillstep;

  // Fill model
  if opt_lddfillmodel then
  begin
    for x := 1 to fvoxelsize - 2 do
      for z := 1 to fvoxelsize - 2 do
        if LDD_CheckFlag(pl2[x, z].flags, LDDF_BLANCINSIDE) = LDDF_BLANCINSIDE then
        begin
          LDD_UnSetFlag(pl2[x, z].flags, LDDF_BLANC);
          LDD_SetFlag(pl2[x, z].flags, LDDF_INVISIBLE);
          pl2[x, z].meterial := 1;
        end;
  end;

  // Thicken model
  if opt_lddthickenmodel then
  begin
    ZeroMemory(@thickxz, SizeOf(thickxz));
    for x := 1 to fvoxelsize - 2 do
      for z := 1 to fvoxelsize - 2 do
        if LDD_CheckFlag(pl2[x, z].flags, LDDF_BLANCINSIDE) = LDDF_BLANCINSIDE then
        begin
          if LDD_CheckFlag(pl2[x - 1, z].flags, LDDF_BLANC) = 0 then
            thickxz[x, z] := 1
          else if LDD_CheckFlag(pl2[x, z - 1].flags, LDDF_BLANC) = 0 then
            thickxz[x, z] := 1
          else if LDD_CheckFlag(pl2[x + 1, z].flags, LDDF_BLANC) = 0 then
            thickxz[x, z] := 1
          else if LDD_CheckFlag(pl2[x, z + 1].flags, LDDF_BLANC) = 0 then
            thickxz[x, z] := 1
        end;
    for x := 1 to fvoxelsize - 2 do
      for z := 1 to fvoxelsize - 2 do
        if thickxz[x, z] = 1 then
        begin
          LDD_UnSetFlag(pl2[x, z].flags, LDDF_BLANC);
          LDD_SetFlag(pl2[x, z].flags, LDDF_INVISIBLE);
          pl2[x, z].meterial := 1;
        end;
  end;

  // Internal supports
  if opt_lddgeneratesupports then
  begin
    for x := 1 to fvoxelsize - 2 do
      for z := 1 to fvoxelsize - 2 do
        if (x mod SUPPORTDISTANCE < SUPPORTWIDTH) or (z mod SUPPORTDISTANCE < SUPPORTWIDTH) then
          if LDD_CheckFlag(pl2[x, z].flags, LDDF_BLANCINSIDE) = LDDF_BLANCINSIDE then
          begin
            LDD_UnSetFlag(pl2[x, z].flags, LDDF_BLANC);
            LDD_SetFlag(pl2[x, z].flags, LDDF_INVISIBLE);
            pl2[x, z].meterial := 1;
          end;
  end;

end;

function TLDDVoxelLayerManager.GetLayer(Index: Integer): lddvoxellayeritems_p;
var
  i: integer;
  minvalidcount: Int64;
  droplayer: TLDDVoxelLayer;
  dropindex: integer;
begin
  if (Index < 0) or (Index >= fnumlayers) then
  begin
    raise Exception.CreateFmt('TLDDVoxelLayerManager.GetLayer(): Invalid layer number %d', [Index]);
    Result := @CachedLayers[0].items;
    Exit;
  end;

  if flayers[Index].fitems = nil then
    for i := 0 to NUMCACHEDLAYERS - 1 do
      if CachedLayers[i].index = Index then
      begin
        flayers[Index].fitems := @CachedLayers[i].items;
        CachedLayers[i].available := False;
        Break;
      end;

  if flayers[Index].fitems = nil then
    for i := 0 to NUMCACHEDLAYERS - 1 do
      if CachedLayers[i].available then
      begin
        flayers[Index].fitems := @CachedLayers[i].items;
        CachedLayers[i].available := False;
        Break;
      end;

  if flayers[Index].fitems <> nil then
  begin
    Result := flayers[Index].fitems;
    flayers[Index].IncValidCount;
    Exit;
  end;

  minvalidcount := High(Int64);
  droplayer := nil;
  dropindex := -1;

  for i := 0 to fnumlayers - 1 do
    if flayers[i].items <> nil then
      if flayers[i].validcount < minvalidcount then
      begin
        droplayer := flayers[i];
        dropindex := i;
        minvalidcount := droplayer.validcount;
      end;

  if (droplayer = nil) or (dropindex < 0) then
  begin
    raise Exception.Create('TLDDVoxelLayerManager.GetLayer(): Validcount integrity failure');
    Result := @CachedLayers[0];
    Exit;
  end;

  droplayer.SaveToTempFile;
  flayers[Index].items := droplayer.items;
  for i := 0 to NUMCACHEDLAYERS - 1 do
    if CachedLayers[i].index = dropindex then
      CachedLayers[i].index := Index;
  droplayer.items := nil;
  flayers[Index].LoadFromTempFile;
  flayers[Index].IncValidCount;
  Result := flayers[Index].items;
end;

// *****************************************************************************
// TLDDBrick()
// *****************************************************************************

constructor TLDDBrick.Create(const amode: LongWord);
begin
  inherited Create;
  fnumcandidates := 0;
  ZeroMemory(@fcandidates, SizeOf(fcandidates));
  fplacedpart := nil;
  fmaterial := -1;
  fxpos := 0;
  fzpos := 0;
  flayer := 0;
  fid := 0;
  flddmgr := nil;
  fmode := amode;
end;

function TLDDBrick.Test(const lddmgr: TLDDVoxelLayerManager; const alayer: Integer; const x, z: Integer): Integer;
var
  i, j: integer;
  sz: integer;
  layer: lddvoxellayeritems_p;
  colors: TDNumberList;
begin
  fnumcandidates := 0;
//  ZeroMemory(@fcandidates, SizeOf(fcandidates));

  flddmgr := lddmgr;
  flayer := alayer;

  fxpos := x;
  fzpos := z;

  Result := 0;

  sz := flddmgr.voxelsize; // Get the size

  layer := flddmgr.Layers[flayer];

  colors := TDNumberList.Create;

  for i := x to MinI(sz - 1, x + XPIVOT_MAX) do
    for j := z to MinI(sz - 1, z + ZPIVOT_MAX) do
      if layer[i, j].placedpartid = 0 then
        if LDD_CheckFlag(layer[i, j].flags, LDDF_BLANC or LDDF_OCCUPIED) = 0 then
          if colors.IndexOf(layer[i, j].meterial) < 0 then
            colors.Add(layer[i, j].meterial);

  for i := 0 to colors.Count - 1 do
    Result := Result + TestMaterial(colors.Numbers[i]);

  colors.Free;

//  LDD_LookUp

  // Gather all posible fits
  // Save them to an array
  // Place temporarly every fit
  // Test again for each fit
  // Repeat last 2 steps to a possible limit due to CPU time
  // Evaluate every result. (test number of connections with prev layer - also test prev layer connections to current)
end;

function TLDDBrick.TestMaterial(const mat: integer): Integer;
var
  lp: lddlookupitem_p;
  layer: lddvoxellayeritems_p;
  prevlayer: lddvoxellayeritems_p;
  prevconnections: TDNumberList;
  i: integer;
  sz: integer;
  c: lddcandidatebrick_p;

  function _test_part(const pp: lddplacedpart_p): Boolean;
  var
    x, z: integer;
    previd: integer;
    nomask: boolean;
  begin
    Result := False;
    if (xpos + pp.maxx >= sz) or (zpos + pp.maxz >= sz) then
      Exit;

    prevconnections.Clear;

    nomask := LDD_CheckFlag(pp.part.flags, LDDF_DONOTCHECKMASK) <> 0;

    for x := xpos to xpos + pp.maxx - 1 do
      for z := zpos to zpos + pp.maxz - 1 do
        if nomask or (pp.mask[z - zpos][x - xpos] = '1') then
        begin
          if layer[x, z].placedpartid > 0 then
            Exit;
          if LDD_CheckFlag(layer[x, z].flags, LDDF_BLANC + LDDF_OCCUPIED) <> 0 then
            Exit;
          if (layer[x, z].meterial <> mat) and (LDD_CheckFlag(layer[x, z].flags, LDDF_INVISIBLE) = 0)  then
            Exit;
            
          if prevlayer <> nil then
          begin
            previd := prevlayer[x, z].placedpartid;
            if previd > 0 then
              if prevconnections.IndexOf(previd) < 0 then
                prevconnections.Add(previd);
          end;
        end;
    Result := True;
  end;

begin
  Result := 0;

  layer := flddmgr.Layers[flayer];
  if flayer > 0 then
    prevlayer := flddmgr.Layers[flayer - 1]
  else
    prevlayer := nil;

  prevconnections := TDNumberList.Create;

  sz := flddmgr.voxelsize;
  lp := LDD_LookUp(mat, fmode);

  if lp <> nil then
    for i := 0 to lp.numplacedparts - 1 do
      if _test_part(lp.placedparts[i]) then
      begin
        c := @fcandidates[fnumcandidates];
        c.material := lp.material;
        c.placedpart := lp.placedparts[i];
        c.x := xpos;
        c.y := flayer;
        c.z := zpos;
        c.area := lp.placedparts[i].part.area;
        c.numbottomconnections := prevconnections.Count;
        EvaluateCandidate(c);
        Inc(fnumcandidates);
        if fnumcandidates = MAXCANDIDATES then
          RemoveACandidate;
        Inc(Result);
      end;

  prevconnections.Free;
end;

function TLDDBrick.EvaluateCandidate(const c: lddcandidatebrick_p): Double;
begin
  c.Score := c.numbottomconnections * 16 + c.area;
  Result := c.Score;
end;

procedure TLDDBrick.RemoveACandidate; // Removes the worse candidate
var
  i, idx: integer;
  score: Double;
begin
  if fnumcandidates = 0 then
    Exit;

  idx := 0;
  score := fcandidates[0].Score;

  for i := 1 to fnumcandidates - 1 do
    if fcandidates[i].Score < score then
    begin
      idx := i;
      score := fcandidates[i].Score;
    end;

  if idx < fnumcandidates - 1 then
    fcandidates[idx] := fcandidates[fnumcandidates - 1];

  Dec(fnumcandidates);
end;

function TLDDBrick.BestCandidate: lddcandidatebrick_p;
var
  i, idx: Integer;
  mx: Double;
begin
  if fnumcandidates = 0 then
  begin
    Result := nil;
    Exit;
  end;

  mx := fcandidates[0].Score;
  idx := 0;
  for i := 1 to fnumcandidates - 1 do
    if fcandidates[i].Score > mx then
    begin
      mx := fcandidates[i].Score;
      idx := i;
    end;

  Result := @fcandidates[idx];
end;

function TLDDBrick.LDDMapX: double;
begin
  Result := LDD_BRICK_WIDTH * fxpos + fplacedpart.xpos;
end;

function TLDDBrick.LDDMapY: double;
begin
  if LDD_CheckFlag(fmode, LDDF_BRICK) <> 0 then
    Result := flayer * LDD_BRICK_HEIGHT
  else
    Result := flayer * LDD_PLATE_HEIGHT
end;

function TLDDBrick.LDDMapZ: double;
begin
  Result := LDD_BRICK_WIDTH * fzpos + fplacedpart.zpos;
end;

// *****************************************************************************
// TLDDVoxelConverter()
// *****************************************************************************

constructor TLDDVoxelConverter.Create(const avox: voxelbuffer_p; const avoxelsize: Integer; const amode: LongWord);
begin
  inherited Create;
  lddmgr := TLDDVoxelLayerManager.Create(avox, avoxelsize);
  fmode := amode;
  groups := TStringList.Create;
  fbricks := nil;
  fnumbricks := 0;
  frealnumbricks := 0;
end;

destructor TLDDVoxelConverter.Destroy;
begin
  lddmgr.Free;
  ClearGroups;
  groups.Free;
  if fbricks <> nil then
    FreeMem(fbricks);
  inherited Destroy;
end;

procedure TLDDVoxelConverter.GrowBricks;
const
  GROWSTEP = 1024;
begin
  if fnumbricks >= frealnumbricks then
  begin
    frealnumbricks := frealnumbricks + GROWSTEP;
    ReallocMem(fbricks, frealnumbricks * SizeOf(lddcandidatebrick_t));
  end;
end;

procedure TLDDVoxelConverter.AddBrick(const b: lddcandidatebrick_p; const layer: lddvoxellayeritems_p);
var
  nl: TDNumberList;
  x, z: Integer;
  pp: lddplacedpart_p;
  mat: integer;
  nomask: boolean;
begin
  GrowBricks;
  fbricks[fnumbricks] := b^;
  nl := groups.Objects[b.y] as TDNumberList;
  nl.Add(fnumbricks);
  Inc(fnumbricks);

  pp := b.placedpart;
  mat := b.material.lddmaterial;

  nomask := LDD_CheckFlag(pp.part.flags, LDDF_DONOTCHECKMASK) <> 0;

  for x := b.x to b.x + pp.maxx - 1 do
    for z := b.z to b.z + pp.maxz - 1 do
      if nomask or (pp.mask[z - b.z][x - b.x] = '1') then
      begin
        layer[x, z].placedpartid := fnumbricks;
        layer[x, z].meterial := mat;
        LDD_SetFlag(layer[x, z].flags, LDDF_OCCUPIED);
        LDD_UnSetFlag(layer[x, z].flags, LDDF_INVISIBLE);
      end;
end;

procedure TLDDVoxelConverter.ClearGroups;
var
  i: integer;
begin
  for i := 0 to groups.Count - 1 do
    groups.Objects[i].Free;
  groups.Clear;
end;

procedure TLDDVoxelConverter._debug_savelayer_placedpartid(const l: Integer);
var
  x, z: integer;
  sz: integer;
  lst: TStringList;
  layer: lddvoxellayeritems_p;
  s: string;
begin
  sz := lddmgr.voxelsize;
  layer := lddmgr.Layers[l];

  lst := TStringList.Create;
  for z := sz div 4 to 3 * sz div 4 - 1 do
  begin
    s := '';
    for x := sz div 4 to 3 * sz div 4 - 1 do
      s := s + IntToStrB4(layer[x, z].placedpartid) + ', ';
    lst.Add(s);
  end;
  lst.SaveToFile('layer' + IntToStrZ4(l) + '.txt');
  lst.free;
end;

procedure TLDDVoxelConverter._debug_savelayer_material(const l: Integer);
var
  x, z: integer;
  sz: integer;
  lst: TStringList;
  layer: lddvoxellayeritems_p;
  s: string;
begin
  sz := lddmgr.voxelsize;
  layer := lddmgr.Layers[l];

  lst := TStringList.Create;
  for z := sz div 4 to 3 * sz div 4 - 1 do
  begin
    s := '';
    for x := sz div 4 to 3 * sz div 4 - 1 do
      s := s + IntToStrB4(layer[x, z].meterial) + ', ';
    lst.Add(s);
  end;
  lst.SaveToFile('layerm' + IntToStrZ4(l) + '.txt');
  lst.free;
end;

procedure TLDDVoxelConverter.ConvertLayer(const id: Integer);
var
  x, z: integer;
  sz: integer;
  loops: integer;
  brick: TLDDBrick;
  layer: lddvoxellayeritems_p;
  best: lddcandidatebrick_p;
begin
  sz := lddmgr.voxelsize;

  brick := TLDDBrick.Create(LDDF_BRICK);
  layer := lddmgr.Layers[id];

  loops := 0;
  repeat
    for x := 0 to sz - 1 do
    begin
      z := 0;
      while z < sz do
      begin
        while LDD_CheckFlag(layer[x, z].flags, LDDF_BLANC + LDDF_OCCUPIED) <> 0 do
        begin
          Inc(z);
          if z = sz then
            Break;
        end;
        if z = sz then
          Break;

        if brick.Test(lddmgr, id, x, z) > 0 then
        begin
          best := brick.BestCandidate;
          if best = nil then
            Exit;
          AddBrick(best, layer);
        end;
        Inc(z);
      end;
    end;
    Inc(loops);
  until not CheckLayerHasGaps(layer) or (loops >= XPIVOT_MAX);

  brick.Free;
end;

function TLDDVoxelConverter.CheckLayerHasGaps(const layer: lddvoxellayeritems_p): Boolean;
var
  x, z: integer;
  sz: integer;
begin
  sz := lddmgr.voxelsize;
  for x := 0 to sz - 1 do
    for z := 0 to sz - 1 do
      if layer[x, z].placedpartid = 0 then
        if LDD_CheckFlag(layer[x, z].flags, LDDF_BLANC or LDDF_OCCUPIED) = 0 then
        begin
          Result := True;
          Exit;
        end;

  Result := False;
end;

procedure TLDDVoxelConverter.Convert;
var
  i: integer;
begin
  ClearGroups;

  for i := 0 to lddmgr.fnumlayers - 1 do
  begin
    groups.AddObject(Format('Group %d', [i + 1]), TDNumberList.Create);
    ConvertLayer(i);
  end;
end;

procedure TLDDVoxelConverter.GenerateLXFML(const lst: TStringList);
var
  i, j: integer;
  bp: {lddplacedpart_p; //}lddcandidatebrick_p;
  sz: integer;
  sgroup: string;
  nl: TDNumberList;
begin
  sz := lddmgr.voxelsize;

  lst.Add('<?xml version="1.0" encoding="UTF-8" standalone="no" ?>');
  lst.Add('<LXFML versionMajor="5" versionMinor="0" name="' + 'ConvertedModel' + '">');
  lst.Add('  <Meta>');
  lst.Add('    <Application name="LEGO Digital Designer" versionMajor="4" versionMinor="3"/>');
  lst.Add('    <Brand name="LDDExtended"/>');
  lst.Add('    <BrickSet version="2670"/>');
  lst.Add('  </Meta>');
  lst.Add('  <Cameras>');
  lst.Add(Format('    <Camera refID="0" fieldOfView="80" distance="%s" transformation="-1,0,0,0,1,0,0,0,-1,0,%s,%s"/>', [LDD_ftoa(sz * 2.0, 4, 1), LDD_ftoa(sz / 2.0, 2, 15), LDD_ftoa(-sz * 2.0, 2, 15)]));
  lst.Add('  </Cameras>');
  lst.Add('  <Bricks cameraRef="0">');

{  for i := 0 to NUMLDDPLACEDPARTS - 1 do
  begin
    bp := @LDDPLACEDPARTS[i];
    lst.Add(
      Format('    <Brick refID="%d" designID="%s">',
        [i, bp.part.partid])
    );

    lst.Add(
      Format('      <Part refID="%d" designID="%s" materials="%d,0,0,0" decoration="0">',
        [i, bp.part.partid, 1])
    );

    lst.Add(
      Format('        <Bone refID="%d" transformation="' + bp.transformation + ',%s,%s,%s">',
        [i, LDD_ftoa(bp.xpos, 2, 15), LDD_ftoa(i * LDD_BRICK_HEIGHT, 2, 15), LDD_ftoa(bp.zpos, 2, 15)])
    );

    lst.Add('        </Bone>');
    lst.Add('      </Part>');
    lst.Add('    </Brick>');
  end;  }

  for i := 0 to fnumbricks - 1 do
  begin
    bp := @fbricks[i];
    lst.Add(
      Format('    <Brick refID="%d" designID="%s">',
        [i, bp.placedpart.partid])
    );

    lst.Add(
      Format('      <Part refID="%d" designID="%s" materials="%d,0,0,0" decoration="0">',
        [i, bp.placedpart.partid, bp.material.lddmaterial])
    );

    lst.Add(
      Format('        <Bone refID="%d" transformation="' + bp.placedpart.transformation + ',%s,%s,%s">',
        [i, LDD_ftoa((bp.x - sz div 2) * LDD_BRICK_WIDTH + bp.placedpart.xpos, 2, 15),
            LDD_ftoa(bp.y * LDD_BRICK_HEIGHT, 2, 15),
            LDD_ftoa((bp.z - sz div 2) * LDD_BRICK_WIDTH + bp.placedpart.zpos, 2, 15)])
    );

    lst.Add('        </Bone>');
    lst.Add('      </Part>');
    lst.Add('    </Brick>');
  end;

  lst.Add('  </Bricks>');
  lst.Add('  <RigidSystems>');
  lst.Add('    <RigidSystem>');
  lst.Add('    </RigidSystem>');
  lst.Add('  </RigidSystems>');
  lst.Add('  <GroupSystems>');
  lst.Add('    <GroupSystem>');

  for i := 0 to groups.Count - 1 do
  begin
    nl := groups.Objects[i] as TDNumberList;
    if nl.Count > 0 then
    begin
      sgroup := Format('%d', [nl.Numbers[0]]);

      for j := 1 to nl.Count - 1 do
        sgroup := sgroup + Format(',%d', [nl.Numbers[j]]);
      lst.Add(Format('      <Group transformation="1,0,0,0,1,0,0,0,1,0,0,0" pivot="0,0,0" partRefs="%s"/>', [sgroup]));
    end;
  end;

  lst.Add('    </GroupSystem>');
  lst.Add('  </GroupSystems>');
  lst.Add('  <BuildingInstructions>');
  lst.Add('  </BuildingInstructions>');
  lst.Add('</LXFML>');
end;

procedure TLDDVoxelConverter.SaveToLXFML(const fname: string);
var
  lst: TStringList;
begin
  lst := TStringList.Create;
  try
    GenerateLXFML(lst);
    lst.SaveToFile(fname);
  finally
    lst.Free;
  end;
end;

procedure TLDDVoxelConverter.SaveToLXF(const fname: string);
var
  lst: TStringList;
  pk3: TZipFile;
  b, b2: TBitmap;
  png: TPngObject;
  buf2d: voxelbuffer2d_t;
  x, y, k: integer;
  ln, ln1, ln2: PLongWordArray;
  m: TMemoryStream;
  idx: integer;
begin
  pk3 := TZipFile.Create;

  // Create the LFX Image
  b := TBitmap.Create;
  try
    b.Width := LXF_PNGSIZE;
    b.Height := LXF_PNGSIZE;
    b.PixelFormat := pf32bit;
    b.Canvas.Brush.Style := bsSolid;
    b.Canvas.Brush.Color := clBlack;
    b.Canvas.Pen.Style := psSolid;
    b.Canvas.Pen.Color := clBlack;
    b.Canvas.FillRect(Rect(0, 0, LXF_PNGSIZE, LXF_PNGSIZE));

    vox_getviewbuffer(lddmgr.vox, lddmgr.voxelsize, @buf2d, vv_front);

    b2 := TBitmap.Create;
    try
      b2.Width := lddmgr.voxelsize;
      b2.Height := lddmgr.voxelsize;
      b2.PixelFormat := pf32bit;
      for y := 0 to b2.Height - 1 do
      begin
        ln := b2.ScanLine[y];
        for x := 0 to b2.Width - 1 do
          ln[x] := RGBSwap(buf2d[x, y]);
      end;

      b.Canvas.StretchDraw(Rect(0, 0, LXF_PNGSIZE, LXF_PNGSIZE), b2);
    finally
      b2.Free;
    end;

    // Image Mask

    // First Pass: Mark image/voxel voids (i.e. zeroes)
    for y := 0 to b.Height - 1 do
    begin
      ln := b.ScanLine[y];
      for x := 0 to b.Width - 1 do
        if ln[x] <> 0 then
          ln[x] := ln[x] or $FF000000
    end;

    // Second Pass: Mark image edges
    for y := 1 to b.Height - 2 do
    begin
      ln := b.ScanLine[y];
      ln1 := b.ScanLine[y - 1];
      ln2 := b.ScanLine[y + 1];
      for x := 1 to b.Width - 2 do
        if ln[x] and $FFFFFF <> 0 then
        begin
          if ln[x - 1] = 0 then
            ln[x - 1] := $FF000000;
          if ln[x + 1] = 0 then
            ln[x + 1] := $FF000000;
          for k := x - 1 to x + 1 do
          begin
            if ln1[k] = 0 then
              ln1[k] := $FF000000;
            if ln2[k] = 0 then
              ln2[k] := $FF000000;
          end;
        end;
    end;

    // Third Pass: Draw the edges and complete mask
    for y := 0 to b.Height - 1 do
    begin
      ln := b.ScanLine[y];
      for x := 0 to b.Width - 1 do
        if ln[x] = $FF000000 then
          ln[x] := $FF080808
        else if ln[x] and $FFFFFF = 0 then
          ln[x] := $FFFFFF
        else
          ln[x] := ln[x] or $FF000000;
    end;

    png := TPngObject.Create;
    png.Assign(b);
    m := TMemoryStream.Create;
    png.SaveToStream(m);
    png.Free;

    AddStreamToPK3(pk3, LXF_PNGNAME, m);
    m.Free;
  finally
    b.Free;
  end;

  lst := TStringList.Create;
  try
    GenerateLXFML(lst);
    idx := pk3.AddFile(LXF_LXFMLNAME);
    pk3.Data[idx] := lst.Text;
    pk3.DateTime[idx] := Now();
  finally
    lst.Free;
  end;

  pk3.SaveToFile(fname);
  pk3.Free;
end;

initialization
  LDD_InitData;

end.
